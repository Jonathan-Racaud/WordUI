using System;
namespace WordUI;

class RadiusProperty: Property,
	this(int Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Radius Value={Value}>");
	}
}

extension WordUI
{
	public static void Radius(int value)
	{
		Attach(new RadiusProperty(value));
	}
}