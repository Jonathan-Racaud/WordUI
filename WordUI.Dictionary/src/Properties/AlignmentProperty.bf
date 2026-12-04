using System;
namespace WordUI;

enum Alignment
{
	Start,
	Center,
	End,
	Stretch
}

class AlignmentProperty: Property,
	this(Alignment Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Alignment Value={Value}>");
	}
}

extension WordUI
{
	public static void Alignment(Alignment value)
	{
		Attach(new AlignmentProperty(value));
	}
}