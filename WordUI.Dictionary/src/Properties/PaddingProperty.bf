using System;

namespace WordUI;

struct Padding: this(float Left, float Top, float Right, float Bottom);

[Property<Padding>("Padding")]
class PaddingProperty {}

extension WordUI
{
	public static void Padding(Padding padding)
	{
		Attach(new PaddingProperty(padding));
	}

	/*public static void PaddingLeft(float value)
	{
		Top().RequireProperty<PaddingProperty>("PaddingProperty").Left = value;
	}

	public static void PaddingRight(float value)
	{
		Top().RequireProperty<PaddingProperty>("PaddingProperty").Right = value;
	}

	public static void PaddingTop(float value)
	{
		Top().RequireProperty<PaddingProperty>("PaddingProperty").Top = value;
	}

	public static void PaddingBottom(float value)
	{
		Top().RequireProperty<PaddingProperty>("PaddingProperty").Bottom = value;
	}*/
}