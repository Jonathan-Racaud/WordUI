using System;

namespace WordUI;

[PropertyString("Text")]
public class TextProperty {}

extension WordUI
{
	[WordFor<TextProperty>]
	public static void Text(String value) {}
}