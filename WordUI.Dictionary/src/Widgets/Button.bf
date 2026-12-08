using System;

namespace WordUI;

extension WordUI
{
	public static void Button()
	{
		Push(.Widget("Button"));
		Background(scope () => {
			Colour(.Green);
			Radius(4);
		});
		Size(.Unconstrained, .Unconstrained);
	}

	public static void Button(String text)
	{
		Button();
		Push(.Component("Text", => TextComponent.Ctor));
		Text(text);
		Colour(.White);
	}
}