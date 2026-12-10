using System;

namespace WordUI;

[Component("Background")]
class BackgroundComponent: DrawableComponent
{
	public void DrawBackground(ICanvas canvas, Widget widget, Rect bounds)
	{
		let color = GetProperty<ColorProperty>()?.Value ?? .Black;
		let radius = GetProperty<RadiusProperty>()?.Value ?? 0;
		let rect = DrawableSizing.Resolve(bounds, DrawableSizing.WidthOf(Properties), DrawableSizing.HeightOf(Properties));

		canvas.FillRoundRect(rect, (float)radius, Paint.Solid(color));
	}

	public void DrawContent(ICanvas canvas, Widget widget, Rect bounds)
	{

	}

	public void DrawForeground(ICanvas canvas, Widget widget, Rect bounds)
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