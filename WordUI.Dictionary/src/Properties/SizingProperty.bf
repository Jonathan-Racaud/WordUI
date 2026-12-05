using System;
namespace WordUI;

enum Sizing
{
	case Unconstrained;
	case Fixed(float);
	case Min(float);
	case Max(float);
	case Percent(float);
	case Range(float min, float max);

	/// Returns the final size given an intrinsic measurement and the parent constraint.
	public float Apply(float intrinsic, float parentConstraint)
	{
		switch (this)
		{
		case .Unconstrained:
			return intrinsic;
		case .Fixed(let v):
			return v;
		case .Min(let v):
			return Math.Max(intrinsic, v);
		case .Max(let v):
			return Math.Min(intrinsic, v);
		case .Percent(let v):
			return parentConstraint * v / 100;
		case .Range(let min, let max):
			return Math.Clamp(intrinsic, min, max);
		}
	}
}

[Property<Sizing>("Width")]
class WidthProperty {}

[Property<Sizing>("Height")]
class HeightProperty {}

extension WordUI
{
	public static void Width(Sizing value)
	{
		Value(value);
		Push(.Property(=> WidthProperty.Ctor));
	}

	public static void Height(Sizing value)
	{
		Value(value);
		Push(.Property(=> HeightProperty.Ctor));
	}

	public static void Sizing(Sizing? width = null, Sizing? height = null)
	{
		if (width.HasValue)
		{
			Width(width.Value);
		}

		if (height.HasValue)
		{
			Height(height.Value);
		}
	}
}