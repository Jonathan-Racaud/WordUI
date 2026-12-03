using System;
namespace WordUI;

class SpacingProperty: Property,
	this(int Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Spacing(int value)
	{
		let w = Top();

		if (w.GetProperty<SpacingProperty>() == null)
		{
			w.AttachProperty(new:alloc SpacingProperty(value));
		}
		else
		{
			w.RequireProperty<SpacingProperty>("SpacingProperty").Value = value;
		}
	}
}