using System;
namespace WordUI;

[Property<float>("Min")]
class MinProperty
{
}

extension WordUI
{
	public static void Min(float min)
	{
		Value(min);
		Push(.Property(=> MinProperty.Ctor));
	}
}