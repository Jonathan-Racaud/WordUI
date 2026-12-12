using System;
namespace WordUI;

[Property<int>("Spacing")]
class SpacingProperty {}

extension WordUI
{
	public static void Spacing(int value)
	{
		Value(value);
		Push(.Property(=> SpacingProperty.Ctor));
	}
}