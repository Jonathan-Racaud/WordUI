using System;
namespace WordUI;

class SpacingProperty: Property,
	this(int Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Spacing Value={Value}>");
	}
}

extension WordUI
{
	public static void Spacing(int value)
	{
		Attach(new SpacingProperty(value));
	}
}