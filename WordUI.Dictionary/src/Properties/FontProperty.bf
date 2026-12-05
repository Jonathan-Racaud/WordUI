using System;

namespace WordUI;

[Property<int>("Font")]
class FontProperty {}

extension WordUI
{
	public static void Font(int value)
	{
		Value(value);
		Push(.Property(=> FontProperty.Ctor));
	}
}