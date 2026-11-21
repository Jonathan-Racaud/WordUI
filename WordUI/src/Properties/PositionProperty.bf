using System;
namespace WordUI;

public class PositionProperty: Property,
	this(float X, float Y)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" X={X} Y={Y}");
	}
}

extension WordUI
{
	public void Position(float x, float y)
	{
		Attach(new:alloc PositionProperty(x, y));
	}

	public void X(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").X = value;
	}

	public void Y(float value)
	{
		Top().RequireProperty<PositionProperty>("PositionProperty").Y = value;
	}
}