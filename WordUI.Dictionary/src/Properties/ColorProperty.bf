using System;
namespace WordUI;

[Property<Couleur>("Colour")]
class ColorProperty {}

extension WordUI
{
	[WordFor<ColorProperty>]
	public static void Colour(Couleur value) {}
}