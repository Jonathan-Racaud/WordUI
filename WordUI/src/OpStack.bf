using System;
using System.Collections;

namespace WordUI;

/**
The stack of UI operations that will be unwind at UI build time to generate the UI tree to be rendered.
It is the class that allows WordUI to function like a concatenative/stack-based programming language would and which allows the
PostFix API to be implemented naturally.
*/
class OpStack
{
	List<Op> stack = new .() ~ DeleteContainerAndDisposeItems!(_);

	/// The allocator used to get copies of passed object and other references so the OpStack can own the memory without
	/// needing the user to care about it.
	BumpAllocator internedObjects = new .() ~ delete _;

	public void Push(Op item)
	{
		stack.Add(item);
	}

	/**
	When pushing an Object onto the OpStack we copy the object so it can be used for the duration of the OpStack lifetime.
	This avoids requiring the user to care about how the internal of the framework works accepting the memory consumption and performance hit incurred by
	such operations. It also reduces access deleted object errors.
	*/
	public void Push<T>(T obj) where T: Object
	{
		Push(.Value(.Create(CopyObject!(obj))));
	}

	/**
	When pushing a StringView onto the OpStack we copy its value so it can be used for the duration of the OpStack lifetime which in most cases exceed the scope in which that StringView has been provided.
	This avoids requiring the user to care about how the internal of the framework works accepting the memory consumption and performance hit incurred by
	such operations. It also reduces access deleted object errors.
	*/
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