using System;
namespace WordUI;

extension WordUI
{
	const String labelName = "Label";

	public static void Label(StringView value)
	{
		Push(.Widget(labelName));
		Push(.Component("Text", => TextComponent.Ctor));
		Text(value);
		Font(12);
		Width(.Unconstrained);
		Height(.Unconstrained);
		Colour(.Black);
	}
}