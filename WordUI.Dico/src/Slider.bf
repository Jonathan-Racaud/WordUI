using System;

using static WordUI.WordUI;

namespace WordUI.Dico;

static
{
	public static void Slider(Ptr value)
	{
		Push(.Widget("Slider"));
		Push(.Component("Slider", => SliderComponent.Ctor));

		Background(scope () => {
			Colour(.(128, 128, 128));
			Radius(3);
			Height(.Fixed(2));
		});

		Bar(scope () => {
			Colour(.Blue);
			Radius(3);
			Height(.Fixed(2));
		});

		Marker(scope () => {
			Colour(.Red);
			Thickness(12);
			Radius(6);
		});

		Mutable(value);
		WordUI.Orientation(.Horizontal);
		Width(.Fixed(200f));
		Height(.Fixed(24f));
	}
}
