using System;
namespace WordUI.Components;

[Component("Absolute")]
class AbsoluteLayout: LayoutComponent
{
	static Dimension ResolveChildSize(Widget child, Dimension available)
	{
		let intrinsic = LayoutEngine.MeasureWidget(child, available);

		float width = intrinsic.Width;
		float height = intrinsic.Height;

		let widthProp = child.GetProperty<WidthProperty>();
		if (widthProp != null)
			width = widthProp.Value.Apply(intrinsic.Width, available.Width);

		let heightProp = child.GetProperty<HeightProperty>();
		if (heightProp != null)
			height = heightProp.Value.Apply(intrinsic.Height, available.Height);

		return .(width, height);
	}

	public Dimension Measure(Widget owner, Dimension constraints)
	{
		let children = owner.GetComponent<ChildrenComponent>();

		if (children == null)
			return .(0, 0);

		float width = 0;
		float height = 0;

		for (let child in children.Items)
		{
			let position = child.GetProperty<PositionProperty>();
			let size = ResolveChildSize(child, constraints);

			width = Math.Max(width, position.Value.X + size.Width);
			height = Math.Max(height, position.Value.Y + size.Height);
		}

		return .(
			Math.Min(width, constraints.Width),
			Math.Min(height, constraints.Height)
		);
	}

	public void Arrange(Widget owner, Rect bounds)
	{
		let children = owner.GetComponent<ChildrenComponent>();

		if (children == null)
			return;

		for (let child in children.Items)
		{
			let position = child.GetProperty<PositionProperty>();
			let size = ResolveChildSize(child, .(bounds.Width, bounds.Height));

			child.Bounds = .(
				bounds.X + position.Value.X,
				bounds.Y + position.Value.Y,
				size.Width,
				size.Height
			);
		}
	}
}
