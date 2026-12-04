using System;

namespace WordUI;

[Property<int>("Font")]
class FontProperty {}

extension WordUI
{
	public static void Font(int size)
	{
		Attach(new FontProperty(size));
	}
}