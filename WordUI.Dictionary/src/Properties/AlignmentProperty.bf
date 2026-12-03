using System;
namespace WordUI;

enum Alignment
{
	Start,
	Center,
	End,
	Stretch
}

class AlignmentProperty: Property,
	this(Alignment Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Alignment(Alignment value)
	{
		let w = Top();

		if (w.GetProperty<AlignmentProperty>() == null)
		{
			w.AttachProperty(new:alloc AlignmentProperty(value));
		}
		else
		{
			w.RequireProperty<AlignmentProperty>("AlignmentProperty").Value = value;
		}
	}
}