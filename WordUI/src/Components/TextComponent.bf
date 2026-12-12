using System;
namespace WordUI;

[Component("TextComponent")]
class TextComponent: DrawableComponent, MeasurableComponent
{
	public void DrawContent(ICanvas canvas, Widget widget, Rect bounds)
	{
		let text = GetProperty<TextProperty>()?.Value ?? "";
		let color = GetProperty<ColorProperty>()?.Value ?? .Black;
		canvas.DrawText(text, bounds, TextStyle(), Paint.Solid(color));
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let text = GetProperty<TextProperty>()?.Value ?? "";
		let canvas = App.Instance != null ? App.Instance.Canvas : null;
		if (canvas == null || text.IsEmpty)
			return .(0, 0);
		let metrics = canvas.MeasureText(text, TextStyle());
		return .(metrics.Width, metrics.Height);
	}

	public void DrawBackground(ICanvas canvas, Widget widget, Rect bounds) => NOP!();
	public void DrawForeground(ICanvas canvas, Widget widget, Rect bounds) => NOP!();
}