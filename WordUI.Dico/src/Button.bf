using System;

using static WordUI.WordUI;

namespace WordUI.Dico;

static
{
	public static void Button()
	{
		Push(.Widget("Button"));
		Background(scope () => {
			Colour(.Black);
			Radius(4);
		});
		Border(scope () => {
			Colour(.Blue);
			Radius(4);
		});
		Size(.Unconstrained, .Unconstrained);
		Padding(.(12, 12, 12, 12));
	}

	public static void Button(String text)
	{
		Button();
		Push(.Component("Text", => TextComponent.Ctor));
		Text(text);
		Colour(.White);
	}
}