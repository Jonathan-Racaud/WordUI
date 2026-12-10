using System;

namespace WordUI;

typealias PPaint = Paint;

public enum StrokeCap
{
	Butt,
	Round,
	Square
}

public enum StrokeJoin
{
	Miter,
	Round,
	Bevel
}

// Outline description for ICanvas stroke calls. Dash is a uniform on/off
// pattern (Dash == 0 means a solid stroke); multi-element dash arrays are
// deferred.
public struct Stroke
{
	public PPaint Paint;
	public float Width;
	public StrokeCap Cap;
	public StrokeJoin Join;
	public float Dash;
	public float DashGap;

	public static Stroke Solid(Couleur color, float width)
	{
		var s = Stroke();
		s.Paint = PPaint.Solid(color);
		s.Width = width;
		s.Cap = .Butt;
		s.Join = .Miter;
		s.Dash = 0;
		s.DashGap = 0;
		return s;
	}
}
