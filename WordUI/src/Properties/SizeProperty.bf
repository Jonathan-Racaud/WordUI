using System;

namespace WordUI;

class SizeProperty: Property,
	this(float Width, float Height)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" Width={Width} Height={Height}");
	}
}

extension WordUI
{
	public void Size(Size size)
	{
		Attach(new:alloc SizeProperty(size.Width, size.Height));
	}

	public void Width(float value)
	{
		Top().RequireProperty<SizeProperty>("SizeProperty").Width = value;
	}

	public void Height(float value)
	{
		Top().RequireProperty<SizeProperty>("SizeProperty").Height = value;
	}
}