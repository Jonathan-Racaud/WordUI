using System;

using static WordUI.WordUI;

namespace WordUI.Dico;

static
{
	const String labelName = "Label";

	public static void Label(StringView value)
	{
		Push(.Widget(labelName));
		Push(.Component("Text", => TextComponent.Ctor));
		Text(value);
		Width(.Unconstrained);
		Height(.Unconstrained);
		Colour(.Black);
	}
}