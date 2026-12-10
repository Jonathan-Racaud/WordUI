using System;
using System.Collections;

namespace WordUI;

class OpStack
{
	List<Op> stack = new .() ~ DeleteContainerAndDisposeItems!(_);
	BumpAllocator internedObjects = new .() ~ delete _;

	public void Push(Op item)
	{
		stack.Add(item);
	}

	public void Push<T>(T obj) where T: Object
	{
		Push(.Value(.Create(CopyObject!(obj))));
	}

	public void Push(StringView str)
	{
		Push(.Value(.Create(CopyObject!(str))));
	}

	public Op Peek()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.Back;
	}

	public Op Pop()
	{
		if (stack.IsEmpty)
		{
			return .None;
		}

		return stack.PopBack();
	}

	public Variant PopValue()
	{
		if (Pop() case .Value(let v)) {
			return v;
		}

		Error!("Failed to pop a value");
	}

	public StringView PopWidget()
	{
		if (Pop() case .Widget(let v)) {
			return v;
		}

		Error!("Failed to pop a widget");
	}

	public PropertyCtor PopProperty()
	{
		if (Pop() case .Property(let v)) {
			return v;
		}

		Error!("Failed to pop a property");
	}

	public ComponentCtor PopComponent()
	{
		if (Pop() case .Component(let n, let v)) {
			return v;
		}

		Error!("Failed to pop a component");
	}

	/*public BehaviorCtor PopBehavior()
	{
		if (Pop() case .Behavior(let v)) {
			return v;
		}

		Error!("Failed to pop a value");
	}*/

	public bool IsEmpty => stack.IsEmpty;
	public int Count => stack.Count;
	public Op At(int i) => stack[i];
	public void RemoveRange(int index, int count) => stack.RemoveRange(index, count);
	public void Clear()
	{
		if (Count != 0)
		{
			for (let item in stack)
			{
				item.Dispose();
			}
			stack.Clear();
		}

		DeleteAndNullify!(internedObjects);
		internedObjects = new .();
	}

	private mixin CopyObject<T>(T obj) where T: Object
	{
		T copy = null;

		if (obj is String)
		{
			copy = new:internedObjects String(obj as String);
		}
		else
		{
			copy = new:internedObjects T();

			Internal.MemCpy((void*)copy, obj, sizeof(T));
		}

		copy
	}

	private mixin CopyObject(StringView str)
	{
		var copy = new:internedObjects String(str);
		copy
	}
}