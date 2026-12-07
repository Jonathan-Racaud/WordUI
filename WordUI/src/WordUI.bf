using System;
using System.Collections;
using System.Diagnostics;

namespace WordUI;

public static class WordUI
{
	public static uint64 CurrentWidgetId { get; private set; }

	/// Restores the widget that postfix configuration words act on after a
	/// conditional scope (Hovered, Pressed, ...) has run its body, so widgets
	/// created inside the body don't leak into the surrounding scope.
	public static void RestoreCurrentWidgetId(uint64 id) => CurrentWidgetId = id;

	enum Mode
	{
		Record,
		Build
	}

	static Mode mode = .Record;
	static OPStackBuffer stackBuffer = new .() ~ delete _;
	static BuildStack buildStack = new .() ~ delete _;
	static List<Component> componentScopes = new .() ~ delete _;
	static WidgetIDTracker idTracker = new .() ~ delete _;

	public static void BeginRecord()
	{
		mode = .Record;

		// This corresponds to the stack 3 frames ago.
		stackBuffer.Current.Clear();
		idTracker.Reset();
		CurrentWidgetId = 0;

		if (!componentScopes.IsEmpty)
		{
			Fail!("Component scopes not closed at start of build!");
		}
	}

	public static OpStack EndRecord()
	{
		if (!componentScopes.IsEmpty)
		{
			Fail!("Unclosed component scopes at end of build!");
		}

		let builtStack = stackBuffer.Current;

		stackBuffer.Advance();

		return builtStack;
	}

	//----- Op Stack Operations
	public static void Push(Op item)
	{
		switch (item)
		{
		case .Open(let name, let isContainer):
		    idTracker.OpenScope(name);
		case .Close(let name, let isContainer):
		    idTracker.CloseScope(name);
		case .Widget(let name):
		    CurrentWidgetId = idTracker.WidgetId(name);
		default: break;
		}

		stackBuffer.Current.Push(item);
	}

	/// Creates a String copy of the StringView `val` and pushes it onto the OpStack
	public static void			Value(StringView val) => stackBuffer.Current.Push(val);

	/// When `val` is an Object, it creates a copy and pushes it onto the OpStack.
	/// ValueTypes are either copied or a reference is used without incurring any new allocation.
	/// The original object is not owned nor managed by the OpStack.
	public static void			Value<T>(T val) where T: Object => stackBuffer.Current.Push(val);

	/// When `val` is an Object, it creates a copy and pushes it onto the OpStack.
	/// ValueTypes are either copied or a reference is used without incurring any new allocation.
	/// The original object is not owned nor managed by the OpStack.
	public static void			Value<T>(T val) where T: ValueType => Ref(val);
	public static void			Ref<T>(T val) where T: Object => stackBuffer.Current.Push(.Value(Variant.Create(val)));
	public static void			Ref<T>(T val) where T: ValueType => stackBuffer.Current.Push(.Value(Variant.Create(val)));
	public static Op 			Pop() => stackBuffer.Current.Pop();
	public static Op			Peek() => stackBuffer.Current.Peek();
	public static Variant 		PopValue() => stackBuffer.Current.PopValue();
	public static PropertyCtor	PopProperty() => stackBuffer.Current.PopProperty();
	public static ComponentCtor	PopComponent() => stackBuffer.Current.PopComponent();
	public static BehaviorCtor	PopBehavior() => stackBuffer.Current.PopBehavior();

	//----- Build Stack Operations
	/*public*/ static void			BuildStackPush(BuildItem item) => buildStack.Push(item);
	/*public*/ static BuildItem		BuildStackPeek() => buildStack.Peek();
	/*public*/ static BuildItem		BuildStackPop() => buildStack.Pop();
	/*public*/ static Widget 		BuildStackPopWidget() => buildStack.PopWidget();
	/*public*/ static Variant 		BuildStackPopValue() => buildStack.PopValue();
	/*public*/ static StringView	BuildStackPopMark() => buildStack.PopMark();

	/*public*/ static Widget BuildStackTop()
	{
		if (buildStack.IsEmpty)
		{
			Fail!("Stack is empty");
		}

		if (buildStack.Peek() case .Widget(let w))
		{
			return w;
		}

		Fail!("BuildStack top is not a widget");
	}

	/*public*/ static Widget CreateWidget(StringView name, uint64 id)
	{
		let w = new Widget(
			id: id,
			name: name,
			components: new .(),
			properties: new .(),
			behaviors: new .()
		);

		BuildStackPush(.Widget(w));

		return w;
	}

	static void Attach<T>(String name) where T: Component => Push(.Component(name, => T.Ctor));
	static void Attach<T>() where T: Property => Push(.Property(=> T.Ctor));
	static void Attach<T>() where T: Behavior => Push(.Behavior(=> T.Ctor));

	static void Attach(String name, Component c)
	{
		BuildStackTop().AttachComponent(name, c);
	}

	static void Attach(Property p)
	{
		BuildStackTop().AttachProperty(p);
	}

	static void Attach(Behavior b)
	{
		BuildStackTop().AttachBehavior(b);
	}

	public static Widget Build(OpStack opStack)
	{
		mode = .Build;
		idTracker.Reset();

		for (let op in opStack.[Friend]stack)
		{
			switch (op)
			{
			case .Open(let name, let isContainer):
				idTracker.OpenScope(name);
				if (isContainer)
					BuildStackPush(.Mark(name));
			case .Close(let name, true):
				let container = BuildStackPopWidget();
				let children = new List<Widget>();

				while (true)
				{
					if (BuildStackPeek() case .Widget(let child))
					{
						children.AddFront(child);
						BuildStackPop();
					}
					else if (BuildStackPeek() case .Mark(let m) && m == name)
					{
						BuildStackPop();
						break;
					}
					else
					{
						Fail!(scope $"Mismatched container: closing '{name}'");
					}
				}

				container.AttachComponent("Children", new ChildrenComponent() { Items = children });
				BuildStackPush(.Widget(container));
				idTracker.CloseScope(name);
			case .Close(let name, false):
				idTracker.CloseScope(name);
			case .Widget(let name):
				let id = idTracker.WidgetId(name);
				CreateWidget(name, id);
			case .Value(let value):
				BuildStackPush(.Value(value));
			case .OpenComponent(let name, let ctor):
				let sName = scope String(name);

				if (BuildStackTop().HasComponent(sName))
				{
					let comp = BuildStackTop().GetComponent(sName);
					componentScopes.Add(comp);
				}
				else
				{
					var comp = (Component)ctor();
					Attach(sName, comp);
					componentScopes.Add(comp);
				}
			case .CloseComponent(let name):
				componentScopes.PopBack();
			case .Component(let name, let ctor):
				let sName = scope String(name);

				if (BuildStackTop().HasComponent(scope .(sName)))
				{
					continue;
				}
				else
				{
					var comp = (Component)ctor();
					Attach(sName, comp);
				}
			case .Property(let ctor):
				let value = BuildStackPopValue();
				let prop = (Property)ctor(value);

				if (componentScopes.Count > 0)
				{
					let scop = componentScopes.Back;
					scop.AttachProperty(prop);
				}
				else
				{
					Attach(prop);
				}
			case .Behavior(let ctor):
				let behavior = ctor();
				Attach(behavior as Behavior);
			default:
				break;
			}
		}

		return BuildStackPopWidget();
	}
}