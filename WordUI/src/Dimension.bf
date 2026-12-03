using System;

namespace WordUI;

// Intrinsic size returned by Component.Measure during the layout pass.
public struct Dimension
{
	public float Width, Height;

	public this(float w, float h)
	{
		Width = w; Height = h;
	}
}
