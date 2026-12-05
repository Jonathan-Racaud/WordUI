using System;
namespace WordUI;

[Property<float>("Grow")]
class GrowProperty {}

extension WordUI
{
	public static void Grow(float value)
	{
		Value(value);
		Push(.Property(=> GrowProperty.Ctor));
	}
}
