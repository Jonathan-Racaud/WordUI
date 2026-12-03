using System;
using System.Collections;

namespace WordUI;

public static class WordUI
{
	static UIStack stack = new .() ~ delete _;
	static List<ComponentScope> componentScopes = new .() ~ delete _;
	static BumpAllocator alloc = new .() ~ delete _;

	public static void Begin()
	{
		if (!stack.IsEmpty)
		{
			Fail!("Stack not empty at start of build!");
		}

		if (!componentScopes.IsEmpty)
		{
			Fail!("Component scopes not closed at start of build!");
		}

		DeleteAndNullify!(alloc);
		alloc = new .();
	}

	public static Widget End()
	{
		if (stack.Count != 1)
		{
			Fail!(scope $"Expected a single Widget on the stack, found {stack.Count}");
		}

		if (!componentScopes.IsEmpty)
		{
			Fail!("Unclosed component scopes at end of build!");
		}

		if (stack.Pop() case .Widget(let w))
		{
			return w;
		}

		Fail!(scope $"Expected a single Widget on the stack, found another type.");
	}

	public static void Push(UIStackItem item)
	{
		stack.Push(item);
	}

	public static UIStackItem Pop()
	{
		return stack.Pop();
	}

	public static UIStackItem Peek()
	{
		return stack.Peek();
	}

	public static StringView PopStr() => stack.PopStr();
	public static int PopInt() => stack.PopInt();
	public static float PopFloat() => stack.PopFloat();
	public static bool PopBool() => stack.PopBool();
	public static Widget PopWidget() => stack.PopWidget();

	public static Widget Top()
	{
		if (stack.IsEmpty)
		{
			Fail!("Stack is empty");
		}

		let top = stack.Peek();

		if (top case .Widget(let w))
		{
			return w;
		}

		Fail!(scope $"Stack top is {top}. Expected a Widget");
	}

	public static Widget CreateWidget(StringView name)
	{
		let w = new:alloc Widget(
			name: new:alloc .(name),
			components: new:alloc .(),
			properties: new:alloc .(),
			behaviors: new:alloc .()
		);

		stack.Push(.Widget(w));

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
		stack.Push(.Mark(name));
	}

	public static void CloseContainer(String name)
	{
		let container = PopWidget();

		int markerIdx = -1;
		StringView openName = default;
		for (int i = stack.Count - 1; i >= 0; i--)
		{
			if (stack.At(i) case .Mark(let n))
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

		let tempChildren = scope List<Widget>();
		let children = new:alloc List<Widget>();

		while (true)
		{
			if (Peek() case .Widget(let w))
			{
				tempChildren.Add(PopWidget());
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

		for (let temp in tempChildren.Reversed)
		{
			children.Add(temp);
		}

		/*for (int i = markerIdx - 1; i < stack.Count - 1; i++)
		{
			switch (stack.At(i))
			{
			case .Widget(let w):
				children.Add(w);
			default:
				let s = scope String();
				stack.At(i).ToString(s);
				Fail!(scope $"Unconsumed {s} on the stack — did you forget a word that consumes it?");
			}
		}*/

		/*stack.RemoveRange(markerIdx, stack.Count - markerIdx);*/
		stack.Pop();
		container.AttachComponent(new:alloc Children() { Items = children });
		stack.Push(.Widget(container));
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
			Fail!("Co component scope is currently open.");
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