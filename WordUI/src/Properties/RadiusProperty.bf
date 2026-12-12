using System;
namespace WordUI;

[Property<int>("Radius")]
class RadiusProperty {}

extension WordUI
{
	public static void Radius(int value)
	{
		Value(value);
		Push(.Property(=> RadiusProperty.Ctor));
	}
}