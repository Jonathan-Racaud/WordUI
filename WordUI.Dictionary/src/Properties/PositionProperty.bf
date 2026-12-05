using System;
namespace WordUI;

public struct Position: this(float X, float Y);

[Property<Position>("Position")]
public class PositionProperty {}

extension WordUI
{
	[WordFor<PositionProperty>]
	public static void Position(Position value) {}

	/*public static void X(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").X = value;
	}

	public static void Y(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").Y = value;
	}*/
}