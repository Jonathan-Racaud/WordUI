using System;
namespace WordUI;

extension WordUI
{
	const String labelName = "Label";

	public static void Label()
	{
		let value = PopValue().Get<String>();

		Push(.Widget(labelName));
		Push(.Component(=> TextComponent.Ctor));

		Text(value);
		Font(12);
		Width(.Unconstrained);
		Height(.Unconstrained);
		Colour(.Black);
	}

	public static void Label(StringView value)
	{
		Value(value);
		Label();
	}
}