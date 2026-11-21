using System;

namespace WordUI;

class FontProperty: Property,
	this(int Size)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" Size={Size}");
	}
}

extension WordUI
{
	public void FontSize(int value)
	{
		Top().RequireProperty<FontProperty>("FontProperty").Size = value;
	}

	public void Font(int size)
	{
		Attach(new:alloc FontProperty(size));
	}
}