using System;

namespace WordUI;

[PropertyString("Text")]
public class TextProperty {}

extension WordUI
{
	public static void Text(StringView value) {
		Value(value);
		Push(.Property(=> TextProperty.Ctor));
	}
}