using System;
namespace WordUI;

enum Orientation
{
	Horizontal,
	Vertical
}

[Property<Orientation>("Orientation")]
class OrientationProperty {}

extension WordUI
{
	public static void Orientation(Orientation value)
	{
		Value(value);
		Push(.Property(=> OrientationProperty.Ctor));
	}
}