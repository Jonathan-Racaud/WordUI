using System;
namespace WordUI;

public struct Ptr
{
	void* ptr;
	Type ptrType;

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

	public T* Get<T>()
	{
		return (T*)ptr;
	}

	public void Set<T>(T val)
	{
		(*(T*)ptr) = val;
	}

	public bool Is<T>() => ptrType == typeof(T);
	public bool Not<T>() => !Is<T>();
	public bool IsNull => ptr == null;
	public bool NotNull => !IsNull;

	public static Ptr Null => Ptr(null, typeof(void));
}