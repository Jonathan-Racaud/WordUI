using System;
using System.Collections;

namespace WordUI;

/**
This represent the stack of built UI element built from an `OpStack`.
It is meant to be used to build the final UI Tree used for rendering.
*/
class BuildStack
{
	List<BuildItem> stack = new .() ~ DeleteContainerAndDisposeItems!(_);

	public void Push(BuildItem item)
	{
		stack.Add(item);
	}

	public BuildItem Peek()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.Back;
	}

	public BuildItem Pop()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.PopBack();
	}

	public Widget PopWidget()
	{
		if (Pop() case .Widget(let v)) {
			return v;
		}

		Error!("Failed to pop a widget");
	}

	public Variant PopValue()
	{
		if (Pop() case .Value(let v)) {
			return v;
		}

		Error!("Failed to pop a value");
	}

	public StringView PopMark()
	{
		if (Pop() case .Mark(let v)) {
			return v;
		}

		Error!("Failed to pop a property");
	}

	public bool IsEmpty => stack.IsEmpty;
	public int Count => stack.Count;
	public BuildItem At(int i) => stack[i];
	public void RemoveRange(int index, int count) => stack.RemoveRange(index, count);
	public void Clear() => stack.Clear();
}