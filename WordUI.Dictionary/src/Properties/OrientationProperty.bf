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
	[WordFor<OrientationProperty>]
	public static void Orientation(Orientation value) {}
}