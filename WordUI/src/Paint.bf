using System;

namespace WordUI;

// How a fill is painted. Solid covers the common case; LinearGradient is a
// two-stop gradient along a Start -> End axis in the shape's local space.
// Multi-stop and radial gradients are deferred.
public enum PaintKind
{
	Solid,
	LinearGradient
}

public struct Paint
{
	public PaintKind Kind;
	public Couleur Color;      // solid color, or gradient start color
	public Couleur EndColor;   // gradient end color
	public Point2 Start;       // gradient start (local space)
	public Point2 End;         // gradient end (local space)
	public float Opacity;      // 0..1 multiplier applied to alpha

	public static Paint Solid(Couleur color)
	{
		var p = Paint();
		p.Kind = .Solid;
		p.Color = color;
		p.EndColor = color;
		p.Opacity = 1;
		return p;
	}

	public static Paint Linear(Point2 start, Point2 end, Couleur startColor, Couleur endColor)
	{
		var p = Paint();
		p.Kind = .LinearGradient;
		p.Start = start;
		p.End = end;
		p.Color = startColor;
		p.EndColor = endColor;
		p.Opacity = 1;
		return p;
	}
}
