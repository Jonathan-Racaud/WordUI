using System;

namespace WordUI;

public enum TextAlignH
{
	Left,
	Center,
	Right
}

public enum TextAlignV
{
	Top,
	Center,
	Bottom
}

// Text drawing/measurement parameters. Size 0 means "use the canvas default
// size". Wrapping, multi-line and overflow ellipsis are deferred.
public struct TextStyle
{
	public float Size;
	public TextAlignH AlignH;
	public TextAlignV AlignV;
}

// Measured size of a text run, in layout space.
public struct TextMetrics
{
	public float Width;
	public float Height;
	public float Ascent;   // distance from top to the baseline (approximate)
	public float Descent;  // distance from baseline to the bottom (approximate)
	public int32 LineCount;
}
