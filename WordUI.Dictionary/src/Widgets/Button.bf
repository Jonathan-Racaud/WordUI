using System;

namespace WordUI;

extension WordUI
{
	public static void Button()
	{
		Push(.Widget("Button"));
		/*Background(scope () => {
			Colour(.(80, 80, 80, 255));
			Radius(4);
		});*/
	}

	public static void Button(String text)
	{
		Button();
		Text(text);
	}
}