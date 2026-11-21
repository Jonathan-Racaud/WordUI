using System;
namespace WordUI;

class ColorProperty: Property,
	this(Color Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public void Color(Color value)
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