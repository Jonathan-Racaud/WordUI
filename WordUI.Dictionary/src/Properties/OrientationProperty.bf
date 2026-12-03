using System;
namespace WordUI;

enum Orientation
{
	Horizontal,
	Vertical
}

class OrientationProperty: Property,
	this(Orientation Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Orientation(Orientation value)
	{
		let w = Top();

		if (w.GetProperty<OrientationProperty>() == null)
		{
			w.AttachProperty(new:alloc OrientationProperty(value));
		}
		else
		{
			w.RequireProperty<OrientationProperty>("OrientationProperty").Value = value;
		}
	}
}