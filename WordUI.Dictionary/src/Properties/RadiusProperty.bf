using System;
namespace WordUI;

class RadiusProperty: Property,
	this(int Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Radius(int value)
	{
		let w = Top();

		if (w.GetProperty<RadiusProperty>() == null)
		{
			w.AttachProperty(new:alloc RadiusProperty(value));
		}
		else
		{
			w.RequireProperty<RadiusProperty>("ColorProperty").Value = value;
		}
	}
}