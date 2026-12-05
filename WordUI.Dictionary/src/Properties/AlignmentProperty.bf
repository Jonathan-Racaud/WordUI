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
	[WordFor<AlignmentProperty>]
	public static void Alignment(Alignment value) {}
}