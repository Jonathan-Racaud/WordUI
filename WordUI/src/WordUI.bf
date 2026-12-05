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
	public static void			Value(StringView val) => stackBuffer.Current.Push(val);
	public static void			Value<T>(T val) where T: Object => stackBuffer.Current.Push(val);
	public static void			Value<T>(T val) where T: ValueType => Push(.Value(Variant.Create(val)));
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

	/*public*/ static void Attach(Component c)
	{
		BuildStackTop().AttachComponent(c);
	}

	/*public*/ static void Attach(Property p)
	{
		BuildStackTop().AttachProperty(p);
	}

	/*public*/ static void Attach(Behavior b)
	{
		BuildStackTop().AttachBehavior(b);
	}

	/*/*public*/ static void OpenContainer(StringView name)
	{
		switch (mode)
		{
		case .Record: Push(.Open(name));
		case .Build: BuildStackPush(.Mark(name));
		}
	}*/

	/*/*public*/ static void CloseContainer(StringView name)
	{
		switch (mode)
		{
		case .Record:
			stackBuffer.Current.Push(.Close(name));
		case .Build:
			let container = BuildStackPopWidget();

			int markerIdx = -1;
			StringView openName = default;
			for (int i = 0; i <= stackBuffer.Current.Count; i++)
			{
				if (stackBuffer.Current.At(i) case .Close(let n))
				{
					markerIdx = i;
					openName = n;
					break;
				}
			}

			if (markerIdx == -1)
				Fail!(scope $"no matching open marker for {name} — missing _{name}()?");
			if (openName != name)
				Fail!(scope $"mismatched containers: closing {name} found an open _{openName}() marker");

			let children = new List<Widget>();

			while (true)
			{
				if (Peek() case .Widget(let widgetName))
				{
					children.Add(CreateWidget(widgetName));
				}
				else if (Peek() case .Close(let closeName) && closeName == openName)
				{
					break;
				}
				else
				{
					let s = Peek().ToString(..scope .());
					Fail!(scope $"Unconsumed {s} on the stack — did you forget a word that consumes it?");
				}
			}

			/*Pop();*/
			container.AttachComponent(new ChildrenComponent() { Items = children });
			BuildStackPush(.Widget(container));
		}
	}*/

	/*public static void BuildContainer(String name, delegate void() build)
	{
		OpenContainer(name);
		build();
		CloseContainer(name);
	}*/

	/*public*/ static void OpenComponentScope(Component component)
	{
		let owner = BuildStackTop();

		componentScopes.Add(.(owner, component));
	}

	/*public*/ static void CloseComponentScope()
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Component scope is currently open.");
		}

		let scop = componentScopes.PopFront();

		scop.Owner.AttachComponent(scop.Component);
	}

	/*public*/ static void ConfigureComponent<T>(T component, delegate void() configure)
		where T: Component
	{
		OpenComponentScope(component);
		configure();
		CloseComponentScope();
	}

	/*public*/ static T GetActiveComponent<T>() where T: Component
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Co component scope is currently open.");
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
			/*case .Obj(let obj):
				BuildStackPush(.Value(.Create(obj)));*/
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