using System;
namespace WordUI;

[Component("TextComponent")]
class TextComponent: DrawableComponent, MeasurableComponent
{
	public void DrawContent(IPainter painter, Widget widget, Rect bounds)
	{
		let text = widget.GetProperty<TextProperty>()?.Value ?? "";
		let color = widget.GetProperty<ColorProperty>()?.Value ?? .Black;
		painter.DrawText(text, bounds.X, bounds.Y, color);
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let text = owner.GetProperty<TextProperty>()?.Value ?? "";
		let painter = App.Instance != null ? App.Instance.Painter : null;
		if (painter == null || text.IsEmpty)
			return .(0, 0);
		return painter.MeasureText(text);
	}

	public void DrawBackground(IPainter painter, Widget widget, Rect bounds) => NOP!();
	public void DrawForeground(IPainter painter, Widget widget, Rect bounds) => NOP!();
}