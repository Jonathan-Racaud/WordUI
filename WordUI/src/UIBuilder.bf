using System;
using System.Collections;

namespace WordUI;

public class UIBuilder
{
	UIStack stack = new .() ~ delete _;
	List<ComponentScope> componentScopes = new .() ~ delete _;
	BumpAllocator stackAlloc = new .() ~ delete _;

	public void Begin()
	{
		if (!stack.IsEmpty)
		{
			Fail!("Stack not empty at start of build!");
		}

		if (!componentScopes.IsEmpty)
		{
			Fail!("Component scopes not closed at start of build!");
		}

		DeleteAndNullify!(stackAlloc);
		stackAlloc = new .();
	}

	public Widget End()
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

	public void Push(UIStackItem item)
	{
		stack.Push(item);
	}

	public UIStackItem Pop()
	{
		return stack.Pop();
	}

	public UIStackItem Peek()
	{
		return stack.Peek();
	}

	public StringView PopStr() => stack.PopStr();
	public int PopInt() => stack.PopInt();
	public float PopFloat() => stack.PopFloat();
	public bool PopBool() => stack.PopBool();
	public Widget PopWidget() => stack.PopWidget();

	public Widget Top()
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

	public Widget CreateWidget(StringView name)
	{
		let w = new:stackAlloc Widget(
			name: new:stackAlloc .(name),
			components: new:stackAlloc .(),
			properties: new:stackAlloc .(),
			behaviors: new:stackAlloc .()
		);

		stack.Push(.Widget(w));

		return w;
	}

	public void Attach(Component c)
	{
		Top().AttachComponent(c);
	}

	public void Attach(Property p)
	{
		Top().AttachProperty(p);
	}

	public void Attach(Behavior b)
	{
		Top().AttachBehavior(b);
	}

	public void OpenContainer(String name)
	{
		stack.Push(.Mark(name));
	}

	public void CloseContainer(String name)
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

		let children = new:stackAlloc List<Widget>();
		for (int i = markerIdx + 1; i < stack.Count; i++)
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
		}

		stack.RemoveRange(markerIdx, stack.Count - markerIdx);
		container.AttachComponent(new:stackAlloc Children() { Items = children });
		stack.Push(.Widget(container));
	}

	public void BuildContainer(String name, delegate void() build)
	{
		OpenContainer(name);
		build();
		CloseContainer(name);
	}

	public void OpenComponentScope(Component component)
	{
		let owner = Top();

		componentScopes.Add(.(owner, component));
	}

	public void CloseComponentScope()
	{
		if (componentScopes.Count == 0)
		{
			Fail!("Co component scope is currently open.");
		}

		let scop = componentScopes.PopFront();

		scop.Owner.AttachComponent(scop.Component);
	}

	public void ConfigureComponent<T>(T component, delegate void() configure)
		where T: Component
	{
		OpenComponentScope(component);
		configure();
		CloseComponentScope();
	}

	public T GetActiveComponent<T>() where T: Component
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