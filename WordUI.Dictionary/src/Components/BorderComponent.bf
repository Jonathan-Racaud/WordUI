using System;

namespace WordUI;

[Component("Border")]
class BorderComponent: DrawableComponent
{
	public void DrawBackground(ICanvas canvas, Widget widget, Rect bounds) => NOP!();
	public void DrawContent(ICanvas canvas, Widget widget, Rect bounds) => NOP!();

	public void DrawForeground(ICanvas canvas, Widget widget, Rect bounds)
	{
		let color = GetProperty<ColorProperty>()?.Value ?? .Black;
		let radius = GetProperty<RadiusProperty>()?.Value ?? 0;
		let thickness = GetProperty<ThicknessProperty>()?.Value ?? 1;

		canvas.StrokeRoundRect(bounds, (float)radius, Stroke.Solid(color, (float)thickness));
	}
}

extension WordUI
{
	public static void Border(delegate void() configure)
	{
		Push(.OpenComponent("Border", => BorderComponent.Ctor));
		configure();
		Push(.CloseComponent("Border"));
	}
}