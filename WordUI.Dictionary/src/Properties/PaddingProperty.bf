using System;

namespace WordUI;

class PaddingProperty: Property,
	this(float Left, float Top, float Right, float Bottom)
{
	public void Describe(String buf)
	{
		buf.Append(scope $"<Padding Left={Left} Top={Top} Right={Right} Bottom={Bottom}>");
	}
}

extension WordUI
{
	public static void Padding(float left = 0, float top = 0, float right = 0, float bottom = 0)
	{
		Attach(new PaddingProperty(left, top, right, bottom));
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