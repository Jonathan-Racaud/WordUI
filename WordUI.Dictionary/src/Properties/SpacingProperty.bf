using System;
namespace WordUI;

[Property<int>("Spacing")]
class SpacingProperty {}

extension WordUI
{
	[WordFor<SpacingProperty>]
	public static void Spacing(int value) {}
}