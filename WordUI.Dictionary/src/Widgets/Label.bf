using System;
namespace WordUI;

extension WordUI
{
	const String labelName = "Label";

	public static void Label()
	{
		let value = PopStr();

		CreateWidget(labelName);
		Attach(new:alloc TextComponent());
		Text(new:alloc .(value));
		Font(12);
		Sizing(.Unconstrained, .Unconstrained);
		Position(0, 0);
		Colour(.Black);
	}

	public static void Label(StringView value)
	{
		Push(.Str(value));
		Label();
	}
}