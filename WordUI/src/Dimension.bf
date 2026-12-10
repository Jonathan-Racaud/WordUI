using System;

namespace WordUI;

/**
Represents the width and height of a component, widget or other classes requiring such properties.
The naming Dimension has been chosen to avoid colliding with the more common term Size which can be used by
different graphics library or by the WordUI own `Size` word to represent the UI concept app developers often manipulate.

This struct is meant to be used at a lower level than what users of WordUI typically manipulate.
*/
public struct Dimension
{
	public float Width, Height;

	public this(float w, float h)
	{
		Width = w; Height = h;
	}
}
