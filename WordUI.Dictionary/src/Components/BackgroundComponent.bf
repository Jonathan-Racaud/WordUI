using System;

namespace WordUI;

class BackgroundComponent: DrawableComponent
{
	public void Describe(String outStr) => NOP!();

	public void DrawBackground(IPainter painter, Widget widget, Rect bounds)
	{
		var color = widget.GetProperty<ColorProperty>();
		let radius = widget.GetProperty<RadiusProperty>();

		if (color == null)
		{
			color = scope:: .(.White);
		}

		if (radius != null)
		{
			painter.FillRoundRect(bounds, radius.Value, color.Value);
		}
		else
		{
			painter.FillRect(bounds, color.Value);
		}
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
		ConfigureComponent(new:alloc BackgroundComponent(), configure);
	}
}