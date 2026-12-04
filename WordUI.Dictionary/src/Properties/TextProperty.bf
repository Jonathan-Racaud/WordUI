using System;

namespace WordUI;

class TextProperty: Property,
	this(StringView Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Text Value=\"{Value}\">");
	}
}

extension WordUI
{
	public static void Text(StringView value)
	{
		Attach(new TextProperty(value));
	}
}