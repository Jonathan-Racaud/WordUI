using System;

namespace WordUI;

[Component("Background")]
class BackgroundComponent: DrawableComponent
{
	public void DrawBackground(IPainter painter, Widget widget, Rect bounds)
	{
		let color = GetProperty<ColorProperty>()?.Value ?? .Black;
		let radius = GetProperty<RadiusProperty>()?.Value ?? 0;

		painter.FillRoundRect(bounds, radius, color);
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
		Push(.OpenComponent("Background", => BackgroundComponent.Ctor));
		configure();
		Push(.CloseComponent("Background"));
	}
}