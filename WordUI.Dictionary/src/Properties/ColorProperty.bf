using System;
namespace WordUI;

[Property<Couleur>("Colour")]
class ColorProperty {}

extension WordUI
{
	public static void Colour(Couleur value)
	{
		Attach(new ColorProperty(value));
	}
}