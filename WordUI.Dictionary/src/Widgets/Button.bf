using System;

namespace WordUI;

extension WordUI
{
	public static void Button()
	{
		CreateWidget("Button");
		Background(scope () => {
			Colour(.(80, 80, 80, 255));
			Radius(4);
		});
	}

	public static void Button(StringView text)
	{
		Button();
		Text(new:alloc .(text));
	}
}