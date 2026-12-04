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
		buf.Append(scope $"<Orientation Value={Value}>");
	}
}

extension WordUI
{
	public static void Orientation(Orientation value)
	{
		Attach(new OrientationProperty(value));
	}
}