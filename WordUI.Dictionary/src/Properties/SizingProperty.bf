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

class WidthProperty: Property,
	this(Sizing Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

class HeightProperty: Property,
	this(Sizing Value)
{
	public void Describe(String buf)
	{
		buf.Append(scope $" {Value}");
	}
}

extension WordUI
{
	public static void Width(Sizing value)
	{
		let w = Top();

		if (w.GetProperty<WidthProperty>() == null)
		{
			w.AttachProperty(new:alloc WidthProperty(value));
		}
		else
		{
			w.RequireProperty<WidthProperty>("WidthProperty").Value = value;
		}
	}

	public static void Height(Sizing value)
	{
		let w = Top();

		if (w.GetProperty<HeightProperty>() == null)
		{
			w.AttachProperty(new:alloc HeightProperty(value));
		}
		else
		{
			w.RequireProperty<HeightProperty>("HeightProperty").Value = value;
		}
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