using System;

namespace WordUI;

[Property<int>("Font")]
class FontProperty {}

extension WordUI
{
	[WordFor<FontProperty>]
	public static void Font(int value) {}
}