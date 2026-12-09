using System;
namespace WordUI;

[Component("ProgressMarker")]
class ProgressMarkerComponent : DrawableComponent
{
	Couleur    ColourOf()    => GetProperty<ColorProperty>()?.Value ?? .Black;
	int        RadiusOf()    => GetProperty<RadiusProperty>()?.Value ?? 0;
	int        ThicknessOf() => GetProperty<ThicknessProperty>()?.Value ?? 0;
	Orientation OrientOf()    => GetProperty<OrientationProperty>()?.Value ?? .Horizontal;

	public void DrawBackground(IPainter p, Widget w, Rect b) => NOP!();
	public void DrawContent(IPainter p, Widget w, Rect b) => NOP!();

	public void DrawForeground(IPainter p, Widget w, Rect b)
	{
		let t = ProgressRange.T(w);
		let color = ColourOf();
		let radius = RadiusOf();

		if (OrientOf() == .Horizontal)
		{
			float len = (float)ThicknessOf();
			if (len <= 0)
				len = b.Height;
			let x = b.X + (b.Width - len) * t;
			p.FillRoundRect(Rect(x, b.Y, len, b.Height), radius, color);
		}
		else
		{
			float len = (float)ThicknessOf();
			if (len <= 0)
				len = b.Width;
			let y = b.Y + (b.Height - len) * (1 - t);
			p.FillRoundRect(Rect(b.X, y, b.Width, len), radius, color);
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
