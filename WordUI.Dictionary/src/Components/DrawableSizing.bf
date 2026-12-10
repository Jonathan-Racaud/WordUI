using System;
using System.Collections;

namespace WordUI;

// Size resolution for the drawable sub-elements of a composite widget (Background,
// Bar, ProgressMarker). These are DrawableComponents on one widget, not child
// widgets, so the layout engine never measures or arranges them: App.DrawWidget
// hands each of them the already-sized widget bounds. This helper applies their
// own Width/Height (Sizing) the way StackLayout/AbsoluteLayout apply per-child
// sizing, with "fill the bounds" as the default when no sizing is present.
static class DrawableSizing
{
	/// Own Width Sizing of a component, ignoring the owner widget's fallback so a
	/// sub-element with no width fills the bounds instead of inheriting the widget's.
	public static Sizing? WidthOf(List<Property> properties)
	{
		for (let p in properties)
		{
			if (p.GetType() == typeof(WidthProperty))
				return ((WidthProperty)p).Value;
		}
		return null;
	}

	/// Own Height Sizing of a component (see WidthOf).
	public static Sizing? HeightOf(List<Property> properties)
	{
		for (let p in properties)
		{
			if (p.GetType() == typeof(HeightProperty))
				return ((HeightProperty)p).Value;
		}
		return null;
	}

	/// Returns a rect centered in `bounds` sized by the given Width/Height; a null
	/// axis fills that dimension of `bounds`.
	public static Rect Resolve(Rect bounds, Sizing? width, Sizing? height)
	{
		float w = bounds.Width;
		if (width.HasValue)
			w = width.Value.Apply(bounds.Width, bounds.Width);

		float h = bounds.Height;
		if (height.HasValue)
			h = height.Value.Apply(bounds.Height, bounds.Height);

		return .(bounds.X + (bounds.Width - w) / 2, bounds.Y + (bounds.Height - h) / 2, w, h);
	}

	/// Resolves one axis of a sub-element: an explicit Sizing wins, then a fixed
	/// `fallback` (e.g. a thumb's Thickness), then fill the parent.
	public static float Axis(float parent, Sizing? sizing, float fallback)
	{
		if (sizing.HasValue)
			return sizing.Value.Apply(parent, parent);
		if (fallback > 0)
			return fallback;
		return parent;
	}
}
