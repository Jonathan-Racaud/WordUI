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
		Attach(new OrientationProperty(value));
	}
}