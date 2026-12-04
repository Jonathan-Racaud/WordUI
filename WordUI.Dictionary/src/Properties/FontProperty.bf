using System;

namespace WordUI;

class FontProperty: Property,
	this(int Size)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Font Size={Size}>");
	}
}

extension WordUI
{
	public static void Font(int size)
	{
		Attach(new FontProperty(size));
	}
}