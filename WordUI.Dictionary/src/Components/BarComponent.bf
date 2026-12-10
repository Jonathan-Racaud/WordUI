using System;
namespace WordUI;

[Component("Bar")]
class BarComponent : DrawableComponent
{
	Couleur    ColourOf() => GetProperty<ColorProperty>()?.Value ?? .Black;
	int        RadiusOf() => GetProperty<RadiusProperty>()?.Value ?? 0;
	Orientation OrientOf() => GetProperty<OrientationProperty>()?.Value ?? .Horizontal;

	public void DrawBackground(ICanvas p, Widget w, Rect b) => NOP!();

	public void DrawContent(ICanvas p, Widget w, Rect b)
	{
		let t = ProgressRange.T(w);
		float x = b.X;
		float y = b.Y;
		float width = b.Width;
		float height = b.Height;

		if (OrientOf() == .Horizontal)
		{
			width *= t;
		}
		else
		{
			height *= t;
			y += b.Height - height;
		}

		if (width <= 0 || height <= 0)
			return;
		p.FillRoundRect(Rect(x, y, width, height), (float)RadiusOf(), Paint.Solid(ColourOf()));
	}

	public void DrawForeground(ICanvas p, Widget w, Rect b) => NOP!();
}

extension WordUI
{
	public static void Bar(delegate void() configure)
	{
		Push(.OpenComponent("Bar", => BarComponent.Ctor));
		configure();
		Push(.CloseComponent("Bar"));
	}
}
