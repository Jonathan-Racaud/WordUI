using System;
namespace WordUI;

enum Alignment
{
	Start,
	Center,
	End,
	Stretch
}

[Property<Alignment>("Alignment")]
class AlignmentProperty {}

extension WordUI
{
	public static void Alignment(Alignment value)
	{
		Attach(new AlignmentProperty(value));
	}
}