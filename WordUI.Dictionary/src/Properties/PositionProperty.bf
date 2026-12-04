using System;
namespace WordUI;

public struct Position: this(float X, float Y);

[Property<Position>("Position")]
public class PositionProperty {}

extension WordUI
{
	public static void Position(float x, float y)
	{
		Attach(new PositionProperty(.(x, y)));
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