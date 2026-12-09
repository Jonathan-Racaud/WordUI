using System;
namespace WordUI;

[Property<Ptr>("MutableProperty")]
class MutableProperty {}

extension WordUI
{
	public static void Mutable(Ptr ptr)
	{
		Value(ptr);
		Push(.Property(=> MutableProperty.Ctor));
	}
}