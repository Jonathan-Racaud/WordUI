using System;
namespace WordUI;

class TextComponent: DrawableComponent, MeasurableComponent
{
	public void Describe(String outStr) => NOP!();

	public void DrawContent(IPainter painter, Widget widget, Rect bounds)
	{
		let text = widget.RequireProperty<TextProperty>("TextProperty");
		let color = widget.GetProperty<ColorProperty>();
		painter.DrawText(text.Value, bounds.X, bounds.Y, color.Value);
	}

	public Size Measure(Widget owner, Size constraints)
	{
		let text = owner.RequireProperty<TextProperty>("TextProperty");
		let painter = WordUIApp.Instance != null ? WordUIApp.Instance.Painter : null;
		if (painter == null || text.Value == null)
			return .(0, 0);
		return painter.MeasureText(text.Value);
	}

	public void DrawBackground(IPainter painter, Widget widget, Rect bounds) => NOP!();
	public void DrawForeground(IPainter painter, Widget widget, Rect bounds) => NOP!();
}