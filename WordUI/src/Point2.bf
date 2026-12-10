using System;

namespace WordUI;

// A 2D coordinate/vector in layout space — the shared point primitive for the
// canvas and (later) hit-testing. Distinct from the Dictionary's `Position`
// property payload and from Raylib's `Vector2`.
public struct Point2
{
	public float X;
	public float Y;

	public this(float x, float y)
	{
		X = x;
		Y = y;
	}

	public static Point2 operator+(Point2 a, Point2 b)
	{
		return .(a.X + b.X, a.Y + b.Y);
	}

	public static Point2 operator-(Point2 a, Point2 b)
	{
		return .(a.X - b.X, a.Y - b.Y);
	}

	public static Point2 operator*(Point2 a, float s)
	{
		return .(a.X * s, a.Y * s);
	}
}
