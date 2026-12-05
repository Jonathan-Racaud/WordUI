using System;
using System.Collections;

namespace WordUI;

public static class WordUI
{
	enum Mode
	{
		Record,
		Build
	}

	static Mode mode = .Record;
	static OPStackBuffer stackBuffer = new .() ~ delete _;
	static BuildStack buildStack = new .() ~ delete _;
	static List<ComponentScope> componentScopes = new .() ~ delete _;

	public static void BeginRecord()
	{
		mode = .Record;

		// This corresponds to the stack 3 frames ago.
		stackBuffer.Current.Clear();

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
	public static void 			Push(Op item) => stackBuffer.Current.Push(item);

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

	/*public*/ static Widget CreateWidget(StringView name)
	{
		let w = new Widget(
			name: name,
			components: new .(),
			properties: new .(),
			behaviors: new .()
		);

		BuildStackPush(.Widget(w));

		return w;
	}

	static void Attach<T>() where T: Component => Push(.Component(=> T.Ctor));
	static void Attach<T>() where T: Property => Push(.Property(=> T.Ctor));
	static void Attach<T>() where T: Behavior => Push(.Behavior(=> T.Ctor));

	static void Attach(Component c)
	{
		BuildStackTop().AttachComponent(c);
	}

	static void Attach(Property p)
	{
		BuildStackTop().AttachProperty(p);
	}

	static void Attach(Behavior b)
	{
		BuildStackTop().AttachBehavior(b);
	}

	static void OpenComponentScope(Component component)
	{
		let owner = BuildStackTop();

		componentScopes.Add(.(owner, component));
	}

	static void CloseComponentScope()
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Component scope is currently open.");
		}

		let scop = componentScopes.PopFront();

		scop.Owner.AttachComponent(scop.Component);
	}

	static void ConfigureComponent<T>(T component, delegate void() configure)
		where T: Component
	{
		OpenComponentScope(component);
		configure();
		CloseComponentScope();
	}

	static T GetActiveComponent<T>() where T: Component
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Component scope is currently open.");
		}

		let scop = componentScopes.Back;

		if (scop.Component is T)
		{
			return (T)scop.Component;
		}

		Fail!(scope $"Active component is not of type {typeof(T)}");
	}

	public static Widget Build(OpStack opStack)
	{
		mode = .Build;

		for (let op in opStack.[Friend]stack)
		{
			switch (op)
			{
			case .Open(let name):
				BuildStackPush(.Mark(name));
			case .Close(let name):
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

				container.AttachComponent(new ChildrenComponent() { Items = children });
				BuildStackPush(.Widget(container));
			case .Widget(let name):
				CreateWidget(name);
			case .Value(let value):
				BuildStackPush(.Value(value));
			case .Component(let ctor):
				let comp = ctor();
				Attach(comp as Component);
			case .Property(let ctor):
				let value = BuildStackPopValue();
				let prop = ctor(value);
				Attach(prop as Property);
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