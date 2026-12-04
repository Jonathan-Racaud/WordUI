using System;
namespace WordUI;

[Property<int>("Spacing")]
class SpacingProperty {}

extension WordUI
{
	public static void Spacing(int value)
	{
		Attach(new SpacingProperty(value));
	}
}