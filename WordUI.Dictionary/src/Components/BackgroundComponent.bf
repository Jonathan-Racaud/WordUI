using System;

namespace WordUI;

class BackgroundComponent: DrawableComponent
{
	public void Describe(String outStr)
	{
		outStr.Set("<BackgroundComponent>");
	}

	public void DrawBackground(IPainter painter, Widget widget, Rect bounds)
	{
		var color = widget.GetProperty<ColorProperty>();
		let radius = widget.GetProperty<RadiusProperty>();

		painter.FillRoundRect(bounds, radius.Value, color.Value);
	}

	public void DrawContent(IPainter painter, Widget widget, Rect bounds)
	{

	}

	public void DrawForeground(IPainter painter, Widget widget, Rect bounds)
	{

	}
}

extension WordUI
{
	public static void Background(delegate void() configure)
	{
		ConfigureComponent(new BackgroundComponent(), configure);
	}
}