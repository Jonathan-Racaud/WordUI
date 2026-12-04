using System;
namespace WordUI;

extension WordUI
{
	const String labelName = "Label";

	public static void Label()
	{
		let value = PopValue().Get<StringView>();

		Push(.Widget(labelName));
		Push(.Component(=> TextComponent.Ctor));

		Push(.Value(Variant.Create(value)));
		Push(.Property(=> TextProperty.Ctor));

		Push(.Value(Variant.Create(12)));
		Push(.Property(=> FontProperty.Ctor));

		Push(.Value(Variant.Create(Sizing(.Unconstrained))));
		Push(.Property(=> WidthProperty.Ctor));

		Push(.Value(Variant.Create(Sizing(.Unconstrained))));
		Push(.Property(=> HeightProperty.Ctor));

		Push(.Value(Variant.Create(Couleur.Black)));
		Push(.Property(=> ColorProperty.Ctor));
	}

	public static void Label(StringView value)
	{
		Push(.Value(Variant.Create(value)));
		Label();
	}
}