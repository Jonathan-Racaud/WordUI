using System;
namespace WordUI;

public class PositionProperty: Property,
	this(float X, float Y)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Position X={X} Y={Y}>");
	}
}

extension WordUI
{
	public static void Position(float x, float y)
	{
		Attach(new PositionProperty(x, y));
	}

	/*public static void X(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").X = value;
	}

	public static void Y(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").Y = value;
	}*/
}