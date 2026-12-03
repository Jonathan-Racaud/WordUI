using System;

namespace WordUI;

class TextProperty: Property,
	this(String Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" Value=\"{Value}\"");
	}
}

extension WordUI
{
	public static void Text(String value)
	{
		Attach(new:alloc TextProperty(value));
	}
}