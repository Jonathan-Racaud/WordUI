using System;
namespace WordUI;

class TextComponent: DrawableComponent, MeasurableComponent
{
	public void Describe(String outStr)
	{
		outStr.Set("<TextComponent>");
	}

	public void DrawContent(IPainter painter, Widget widget, Rect bounds)
	{
		let text = widget.GetProperty<TextProperty>();
		let color = widget.GetProperty<ColorProperty>();
		painter.DrawText(text.Value, bounds.X, bounds.Y, color.Value);
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let text = owner.GetProperty<TextProperty>();
		let painter = App.Instance != null ? App.Instance.Painter : null;
		if (painter == null || text.Value.IsEmpty)
			return .(0, 0);
		return painter.MeasureText(text.Value);
	}

	public void DrawBackground(IPainter painter, Widget widget, Rect bounds) => NOP!();
	public void DrawForeground(IPainter painter, Widget widget, Rect bounds) => NOP!();
}