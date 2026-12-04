using System;
namespace WordUI;

class ColorProperty: Property,
	this(Couleur Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Couleur Value={Value}>");
	}
}

extension WordUI
{
	public static void Colour(Couleur value)
	{
		Attach(new ColorProperty(value));
	}
}