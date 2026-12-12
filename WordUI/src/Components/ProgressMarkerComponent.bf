using System;
namespace WordUI;

[Component("ProgressMarker")]
class ProgressMarkerComponent : DrawableComponent
{
	Couleur    ColourOf()    => GetProperty<ColorProperty>()?.Value ?? .Black;
	int        RadiusOf()    => GetProperty<RadiusProperty>()?.Value ?? 0;
	int        ThicknessOf() => GetProperty<ThicknessProperty>()?.Value ?? 0;
	Orientation OrientOf()    => GetProperty<OrientationProperty>()?.Value ?? .Horizontal;

	public void DrawBackground(ICanvas p, Widget w, Rect b) => NOP!();
	public void DrawContent(ICanvas p, Widget w, Rect b) => NOP!();

	public void DrawForeground(ICanvas p, Widget w, Rect b)
	{
		let t = ProgressRange.T(w);
		let color = ColourOf();
		let radius = RadiusOf();
		let thickness = (float)ThicknessOf();

		float thumbW = DrawableSizing.Axis(b.Width, DrawableSizing.WidthOf(Properties), thickness);
		float thumbH = DrawableSizing.Axis(b.Height, DrawableSizing.HeightOf(Properties), thickness);

		if (thumbW <= 0 || thumbH <= 0)
			return;

		if (OrientOf() == .Horizontal)
		{
			let x = b.X + (b.Width - thumbW) * t;
			let y = b.Y + (b.Height - thumbH) / 2;
			p.FillRoundRect(Rect(x, y, thumbW, thumbH), (float)radius, Paint.Solid(color));
		}
		else
		{
			let x = b.X + (b.Width - thumbW) / 2;
			let y = b.Y + (b.Height - thumbH) * (1 - t);
			p.FillRoundRect(Rect(x, y, thumbW, thumbH), (float)radius, Paint.Solid(color));
		}
	}
}

extension WordUI
{
	public static void Marker(delegate void() configure)
	{
		Push(.OpenComponent("ProgressMarker", => ProgressMarkerComponent.Ctor));
		configure();
		Push(.CloseComponent("ProgressMarker"));
	}
}
