using System;
namespace WordUI.Components;

class AbsoluteLayout: Component, LayoutComponent
{
	public void Describe(String outStr)
	{
		outStr.Append("");
	}

	public Size Measure(Widget owner, Size constraints)
	{
		let children = owner.GetComponent<Children>();

		if (children == null)
		{
		    return .(0, 0);
		}

		float width = 0;
		float height = 0;

		for (let child in children.Items)
		{
		    let position = child.RequireProperty<PositionProperty>("AbsoluteLayout");
		    let size = child.RequireProperty<SizeProperty>("AbsoluteLayout");

		    width = Math.Max(width, position.X + size.Width);
		    height = Math.Max(height, position.Y + size.Height);
		}

		return .(
		    Math.Min(width, constraints.Width),
		    Math.Min(height, constraints.Height)
		);
	}

	public void Arrange(Widget owner, Rect bounds)
	{
		let children = owner.GetComponent<Children>();

		if (children == null)
		    return;

		for (let child in children.Items)
		{
		    let position = child.RequireProperty<PositionProperty>("AbsoluteLayout");
		    let size = child.RequireProperty<SizeProperty>("AbsoluteLayout");

		    child.Bounds = .(
		        bounds.X + position.X,
		        bounds.Y + position.Y,
		        size.Width,
		        size.Height
		    );
		}
	}
}