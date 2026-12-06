using System;

namespace WordUI;

[Component("Border")]
class BorderComponent: DrawableComponent
{
	public void DrawBackground(IPainter painter, Widget widget, Rect bounds) => NOP!();
	public void DrawContent(IPainter painter, Widget widget, Rect bounds) => NOP!();

	public void DrawForeground(IPainter painter, Widget widget, Rect bounds)
	{
		let color = GetProperty<ColorProperty>()?.Value ?? .Black;
		let radius = GetProperty<RadiusProperty>()?.Value ?? 0;
		let thickness = GetProperty<ThicknessProperty>()?.Value ?? 1;

		painter.DrawRoundRect(bounds, radius, thickness, color);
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