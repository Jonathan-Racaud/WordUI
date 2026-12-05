using System;

namespace WordUI;

[Component("StackLayout")]
class StackLayout: LayoutComponent
{
	static Orientation MainAxisOf(Widget w)
	{
		let o = w.GetProperty<OrientationProperty>();
		if (o == null)
			return .Horizontal;
		return o.Value;
	}

	static float SpacingOf(Widget w)
	{
		let s = w.GetProperty<SpacingProperty>();
		if (s == null)
			return 0;
		return (float)s.Value;
	}

	static Alignment AlignmentOf(Widget w)
	{
		let a = w.GetProperty<AlignmentProperty>();
		if (a == null)
			return .Start;
		return a.Value;
	}

	static float MainOf(Dimension d, Orientation o)
	{
		if (o == .Horizontal)
			return d.Width;
		return d.Height;
	}

	static float CrossOf(Dimension d, Orientation o)
	{
		if (o == .Horizontal)
			return d.Height;
		return d.Width;
	}

	static PaddingConstraint PaddingOf(Widget w)
	{
		let p = w.GetProperty<PaddingProperty>();
		if (p == null)
			return .(0,0,0,0);
		return p.Value;
	}

	static float GrowOf(Widget w)
	{
		let g = w.GetProperty<GrowProperty>();
		if (g == null)
			return 0;
		return g.Value;
	}

	static Dimension MeasureChild(Widget child, Dimension content)
	{
		let intrinsic = LayoutEngine.MeasureWidget(child, content);

		float width = intrinsic.Width;
		float height = intrinsic.Height;

		let widthProp = child.GetProperty<WidthProperty>();
		if (widthProp != null)
			width = widthProp.Value.Apply(intrinsic.Width, content.Width);

		let heightProp = child.GetProperty<HeightProperty>();
		if (heightProp != null)
			height = heightProp.Value.Apply(intrinsic.Height, content.Height);

		return .(width, height);
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let children = owner.GetComponent<ChildrenComponent>();

		var main = MainAxisOf(owner);
		var spacing = SpacingOf(owner);
		let pad = PaddingOf(owner);

		float padL = pad.Left;
		float padT = pad.Top;
		float padR = pad.Right;
		float padB = pad.Bottom;

		float contentWidth = constraints.Width - (padL + padR);
		if (contentWidth < 0)
			contentWidth = 0;
		float contentHeight = constraints.Height - (padT + padB);
		if (contentHeight < 0)
			contentHeight = 0;

		float mainSum = 0;
		float crossMax = 0;
		int count = 0;

		if (children != null)
		{
			for (let child in children.Items)
			{
				let size = MeasureChild(child, .(contentWidth, contentHeight));
				mainSum += MainOf(size, main);

				let cross = CrossOf(size, main);
				if (cross > crossMax)
					crossMax = cross;

				count++;
			}
		}

		if (count > 1)
			mainSum += spacing * (count - 1);

		float totalWidth = (main == .Horizontal ? mainSum : crossMax) + (padL + padR);
		float totalHeight = (main == .Horizontal ? crossMax : mainSum) + (padT + padB);

		return .(totalWidth, totalHeight);
	}

	public void Arrange(Widget owner, Rect bounds)
	{
		let children = owner.GetComponent<ChildrenComponent>();
		if (children == null)
			return;

		var main = MainAxisOf(owner);
		var spacing = SpacingOf(owner);
		var align = AlignmentOf(owner);
		let pad = PaddingOf(owner);

		float padL = pad.Left;
		float padT = pad.Top;
		float padR = pad.Right;
		float padB = pad.Bottom;

		float contentWidth = bounds.Width - (padL + padR);
		if (contentWidth < 0)
			contentWidth = 0;
		float contentHeight = bounds.Height - (padT + padB);
		if (contentHeight < 0)
			contentHeight = 0;

		float contentMain = main == .Horizontal ? contentWidth : contentHeight;
		float contentCross = main == .Horizontal ? contentHeight : contentWidth;

		// First pass: total base size and grow factors, then compute the leftover.
		float baseMain = 0;
		float totalGrow = 0;
		int count = 0;
		for (let child in children.Items)
		{
			let size = MeasureChild(child, .(contentWidth, contentHeight));
			baseMain += MainOf(size, main);
			float grow = GrowOf(child);
			if (grow > 0)
				totalGrow += grow;
			count++;
		}

		float fixedMain = baseMain;
		if (count > 1)
			fixedMain += spacing * (count - 1);

		float leftover = contentMain - fixedMain;
		if (leftover < 0)
			leftover = 0;

		// Second pass: place each child, adding its share of the leftover.
		float cursor = 0;
		for (let child in children.Items)
		{
			let size = MeasureChild(child, .(contentWidth, contentHeight));
			float childMain = MainOf(size, main);
			float childCross = CrossOf(size, main);

			float grow = GrowOf(child);
			if (grow > 0 && totalGrow > 0)
				childMain += leftover * (grow / totalGrow);

			float crossOffset = 0;
			if (align == .Stretch)
			{
				childCross = contentCross;
			}
			else if (align == .Center)
			{
				crossOffset = (contentCross - childCross) / 2;
			}
			else if (align == .End)
			{
				crossOffset = contentCross - childCross;
			}

			if (main == .Horizontal)
			{
				child.Bounds = .(bounds.X + padL + cursor, bounds.Y + padT + crossOffset, childMain, childCross);
			}
			else
			{
				child.Bounds = .(bounds.X + padL + crossOffset, bounds.Y + padT + cursor, childCross, childMain);
			}

			cursor += childMain + spacing;
		}
	}
}
