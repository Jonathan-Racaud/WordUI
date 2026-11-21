using System;
namespace WordUI;

extension WordUI
{
	const String labelName = "Label";

	public void Label()
	{
		let value = PopStr();

		CreateWidget(labelName);
		Text(scope .(value));
		Font(12);
		Color(.Black);
	}

	public void Label(StringView value)
	{
		Str(value);
		Label();
	}
}