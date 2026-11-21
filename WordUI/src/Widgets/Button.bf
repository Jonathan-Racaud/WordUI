using System;

namespace WordUI;

extension WordUI
{
	public void Button()
	{
		CreateWidget("Button");
		Background(scope () => {
			Color(.(80, 80, 80, 255));
			Radius(4);
		});
		/*Border(scope () => {
			Stroke(.(120, 120, 120, 255));
			StrokeWidth(1);
			Radius(4);
		});*/
		/*Padding(8);*/
	}

	public void Button(StringView text)
	{
		Button();
		Text(new:alloc .(text));
	}
}