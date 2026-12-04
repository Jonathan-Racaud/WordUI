using System;
using System.Collections;

namespace WordUI;

class UIStack
{
	List<UIStackItem> stack = new .() ~ delete _;

	public void Push(UIStackItem item)
	{
		stack.AddFront(item);
	}

	public UIStackItem Peek()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.Front;
	}

	public UIStackItem Pop()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.PopFront();
	}

	public StringView PopStr()
	{
		if (Pop() case .Str(let s)) {
			return s;
		}

		Error!("Failed to pop a String");
	}

	public int PopInt()
	{
		if (Pop() case .Int(let v)) {
			return v;
		}

		Error!("Failed to pop an int");
	}

	public float PopFloat()
	{
		if (Pop() case .Float(let v)) {
			return v;
		}

		Error!("Failed to pop an float");
	}

	public bool PopBool()
	{
		if (Pop() case .Bool(let v)) {
			return v;
		}

		Error!("Failed to pop a bool");
	}

	public Widget PopWidget()
	{
		if (Pop() case .Widget(let v)) {
			return v;
		}

		Error!("Failed to pop a widget");
	}

	public bool IsEmpty => stack.IsEmpty;
	public int Count => stack.Count;
	public UIStackItem At(int i) => stack[i];
	public void RemoveRange(int index, int count) => stack.RemoveRange(index, count);
	public void Clear()
	{
		ClearAndDisposeItems!(stack);
	}
}