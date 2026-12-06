using System;
namespace WordUI;

[Property<int>("Thickness")]
class ThicknessProperty {}

extension WordUI
{
	public static void Thickness(int value)
	{
		Value(value);
		Push(.Property(=> ThicknessProperty.Ctor));
	}
}