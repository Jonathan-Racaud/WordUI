using System;
namespace WordUI;

class ColorProperty: Property,
	this(Couleur Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Colour(Couleur value)
	{
		let w = Top();

		if (w.GetProperty<ColorProperty>() == null)
		{
			w.AttachProperty(new:alloc ColorProperty(value));
		}
		else
		{
			w.RequireProperty<ColorProperty>("ColorProperty").Value = value;
		}
	}
}