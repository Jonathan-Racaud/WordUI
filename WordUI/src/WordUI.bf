using System;
using System.Collections;

namespace WordUI;

public static class WordUI
{
	class UIStackBuffer
	{
		UIStack stackA = new .() ~ delete _;
		UIStack stackB = new .() ~ delete _;
		UIStack stackC = new .() ~ delete _;

		public UIStack Current { get; private set; }

		public this()
		{
			Current = stackA;
		}

		public void Advance()
		{
			if (Current == stackA)
			{
				Current = stackB;
			}
			else if (Current == stackB)
			{
				Current = stackC;
			}
			else if (Current == stackC)
			{
				Current = stackA;
			}
		}
	}

	static UIStackBuffer stackBuffer = new .() ~ delete _;

	static List<ComponentScope> componentScopes = new .() ~ delete _;
	/*static BumpAllocator alloc = new .() ~ delete _;*/

	public static void Begin()
	{
		// This corresponds to the stack 3 frames ago.
		stackBuffer.Current.Clear();

		if (!componentScopes.IsEmpty)
		{
			Fail!("Component scopes not closed at start of build!");
		}
	}

	public static UIStack End()
	{
		if (!componentScopes.IsEmpty)
		{
			Fail!("Unclosed component scopes at end of build!");
		}

		let builtStack = stackBuffer.Current;

		stackBuffer.Advance();

		return builtStack;
	}

	public static void Push(UIStackItem item)
	{
		stackBuffer.Current.Push(item);
	}

	public static UIStackItem Pop()
	{
		return stackBuffer.Current.Pop();
	}

	public static UIStackItem Peek()
	{
		return stackBuffer.Current.Peek();
	}

	public static StringView PopStr() => stackBuffer.Current.PopStr();
	public static int PopInt() => stackBuffer.Current.PopInt();
	public static float PopFloat() => stackBuffer.Current.PopFloat();
	public static bool PopBool() => stackBuffer.Current.PopBool();
	public static Widget PopWidget() => stackBuffer.Current.PopWidget();

	public static Widget Top()
	{
		if (stackBuffer.Current.IsEmpty)
		{
			Fail!("Stack is empty");
		}

		let top = stackBuffer.Current.Peek();

		if (top case .Widget(let w))
		{
			return w;
		}

		Fail!(scope $"Stack top is {top}. Expected a Widget");
	}

	public static Widget CreateWidget(StringView name)
	{
		let w = new Widget(
			name: name,
			components: new .(),
			properties: new .(),
			behaviors: new .()
		);

		stackBuffer.Current.Push(.Widget(w));

		return w;
	}

	public static void Attach(Component c)
	{
		Top().AttachComponent(c);
	}

	public static void Attach(Property p)
	{
		Top().AttachProperty(p);
	}

	public static void Attach(Behavior b)
	{
		Top().AttachBehavior(b);
	}

	public static void OpenContainer(String name)
	{
		stackBuffer.Current.Push(.Mark(name));
	}

	public static void CloseContainer(String name)
	{
		/*stackBuffer.Current.Push(.Mark(name));*/
		let container = PopWidget();

		int markerIdx = -1;
		StringView openName = default;
		for (int i = 0; i <= stackBuffer.Current.Count; i++)
		{
			if (stackBuffer.Current.At(i) case .Mark(let n))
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
			if (Peek() case .Widget(let w))
			{
				children.Add(PopWidget());
			}
			else if (Peek() case .Mark(let m) && m == openName)
			{
				break;
			}
			else
			{
				let s = Pop().ToString(..scope .());
				Fail!(scope $"Unconsumed {s} on the stack — did you forget a word that consumes it?");
			}
		}

		/*for (int i = markerIdx - 1; i < stackBuffer.CurrentCount - 1; i++)
		{
			switch (stackBuffer.CurrentAt(i))
			{
			case .Widget(let w):
				children.Add(w);
			default:
				let s = scope String();
				stackBuffer.CurrentAt(i).ToString(s);
				Fail!(scope $"Unconsumed {s} on the stack — did you forget a word that consumes it?");
			}
		}*/

		/*stackBuffer.CurrentRemoveRange(markerIdx, stackBuffer.CurrentCount - markerIdx);*/
		Pop();
		container.AttachComponent(new Children() { Items = children });
		Push(.Widget(container));
	}

	public static void BuildContainer(String name, delegate void() build)
	{
		OpenContainer(name);
		build();
		CloseContainer(name);
	}

	public static void OpenComponentScope(Component component)
	{
		let owner = Top();

		componentScopes.Add(.(owner, component));
	}

	public static void CloseComponentScope()
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Component scope is currently open.");
		}

		let scop = componentScopes.PopFront();

		scop.Owner.AttachComponent(scop.Component);
	}

	public static void ConfigureComponent<T>(T component, delegate void() configure)
		where T: Component
	{
		OpenComponentScope(component);
		configure();
		CloseComponentScope();
	}

	public static T GetActiveComponent<T>() where T: Component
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
}