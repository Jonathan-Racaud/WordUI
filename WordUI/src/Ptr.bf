using System;
namespace WordUI;

/**
To app developers: You use this struct to wrap the address of a app state variable you want one widgets to control.

Wraps any kind of class/struct/primitive types while providing quality of life method to manage `void*`.
It is meant to be used in tandem with the `MutableProperty` which is a special property that makes `UpdateableComponent` work.

You should approach using a `Ptr` struct as if you were manipulating a `void*`. The different generic methods are convenience method to help
in using the `MutableProperty` and implementing `UpdateableComponent`.
*/
public struct Ptr
{
	void* ptr;
	Type ptrType;

	/**
	Takes an immutable reference of a given value and stores its address.
	The given value should outlive the UI scope in which it was given to avoid errors due to accessing deleted values.
	A `Ptr` struct do not manage the memory of the given value. It can only set its value.
	*/
	public this<T>(in T val)
	{
		ptr = &val;
		ptrType = typeof(T);
	}

	public this(void* val, Type type)
	{
		ptr = val;
		ptrType = type;
	}

	/// Returns the pointer to the stored value if the types matches, null otherwise.
	public T* TryGet<T>()
	{
		if (typeof(T) == ptrType)
		{
			return (T*)ptr;
		}

		return null;
	}

	/// Sets the value pointed to by `Ptr` if the type matches otherwise nothing happens.
	public void Set<T>(T val)
	{
		if (typeof(T) != ptrType)
		{
			return;
		}

		(*(T*)ptr) = val;
	}

	public bool Is<T>() => ptrType == typeof(T);
	public bool Not<T>() => !Is<T>();
	public bool IsNull => ptr == null;
	public bool NotNull => !IsNull;

	public static Ptr Null => Ptr(null, typeof(void));
}