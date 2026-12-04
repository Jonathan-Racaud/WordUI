using System;

namespace WordUI;

class StackLayout: Component, LayoutComponent
{
	public void Describe(String outStr)
	{
		outStr.Set("<StackLayout>");
	}

	static Orientation MainAxisOf(Widget w)
	{
		let o = w.GetProperty<OrientationProperty>();
		/*if (o == null)
			return .Horizontal;*/
		return o.Value;
	}

	static float SpacingOf(Widget w)
	{
		let s = w.GetProperty<SpacingProperty>();
		/*if (s == null)
			return 0;*/
		return (float)s.Value;
	}

	static Alignment AlignmentOf(Widget w)
	{
		let a = w.GetProperty<AlignmentProperty>();
		/*if (a == null)
			return .Start;*/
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

	static Dimension MeasureChild(Widget child, Dimension content)
	{
		let intrinsic = LayoutEngine.MeasureWidget(child, content);

		float width = intrinsic.Width;
		float height = intrinsic.Height;

		let widthProp = child.GetProperty<WidthProperty>();
		/*if (widthProp != null)*/
		width = widthProp.Value.Apply(intrinsic.Width, content.Width);

		let heightProp = child.GetProperty<HeightProperty>();
		/*if (heightProp != null)*/
		height = heightProp.Value.Apply(intrinsic.Height, content.Height);

		return .(width, height);
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let children = owner.GetComponent<Children>();

		Orientation main = MainAxisOf(owner);
		float spacing = SpacingOf(owner);

		let pad = owner.GetProperty<PaddingProperty>();
		float padL = pad.Left;
		float padT = pad.Top;
		float padR = pad.Right;
		float padB = pad.Bottom;

		/*if (pad != null)
		{
			padL = pad.Left;
			padT = pad.Top;
			padR = pad.Right;
			padB = pad.Bottom;
		}*/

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
		let children = owner.GetComponent<Children>();
		if (children == null)
			return;

		Orientation main = MainAxisOf(owner);
		float spacing = SpacingOf(owner);
		Alignment align = AlignmentOf(owner);

		let pad = owner.GetProperty<PaddingProperty>();
		float padL = pad.Left;
		float padT = pad.Top;
		float padR = pad.Right;
		float padB = pad.Bottom;

		/*if (pad != null)
		{
			padL = pad.Left;
			padT = pad.Top;
			padR = pad.Right;
			padB = pad.Bottom;
		}*/

		float contentWidth = bounds.Width - (padL + padR);
		if (contentWidth < 0)
			contentWidth = 0;
		float contentHeight = bounds.Height - (padT + padB);
		if (contentHeight < 0)
			contentHeight = 0;

		float contentCross = main == .Horizontal ? contentHeight : contentWidth;

		float cursor = 0;
		for (let child in children.Items)
		{
			let size = MeasureChild(child, .(contentWidth, contentHeight));
			float childMain = MainOf(size, main);
			float childCross = CrossOf(size, main);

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
