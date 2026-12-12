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
		Value(value);
		Push(.Property(=> AlignmentProperty.Ctor));
	}
}