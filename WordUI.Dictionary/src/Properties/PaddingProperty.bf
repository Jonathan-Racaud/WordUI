using System;

namespace WordUI;

struct PaddingConstraint: this(float Left, float Top, float Right, float Bottom);

[Property<PaddingConstraint>("Padding")]
class PaddingProperty {}

extension WordUI
{
	[WordFor<PaddingProperty>]
	public static void Padding(PaddingConstraint value) {}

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