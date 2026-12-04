using System;

namespace WordUI;

[PropertyString("Text")]
public class TextProperty {}

extension WordUI
{
	public static void Text(StringView value) => Text(scope String(value));
	public static void Text(String value)
	{
		Attach(new TextProperty(value));
	}
}