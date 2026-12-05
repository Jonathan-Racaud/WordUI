using System;
namespace WordUI;

[Property<Couleur>("Colour")]
class ColorProperty {}

extension WordUI
{
	public static void Colour(Couleur value)
	{
		Value(value);
		Push(.Property(=> ColorProperty.Ctor));
	}
}