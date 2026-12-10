using System;
namespace WordUI;

/**
Orchestrate the Layout stage of the framework by delegating the measurement and arrangement of widgets to LayoutComponents a widget might have.
*/
public class LayoutEngine
{
	public void Run(Widget root, Rect available)
	{
		MeasureWidget(root, .(available.Width, available.Height));
		ArrangeWidget(root, available);
	}

	public static Dimension MeasureWidget(Widget widget, Dimension constraints)
	{
		let layout = widget.GetComponent<LayoutComponent>();

		if (layout != null)
		    return layout.Measure(widget, constraints);

		float width = 0;
		float height = 0;

		for (let component in widget.Components.Values)
		{
		    let measurable = component as MeasurableComponent;

		    if (measurable != null)
		    {
		        let size = measurable.Measure(widget, constraints);
		        width = Math.Max(width, size.Width);
		        height = Math.Max(height, size.Height);
		    }
		}

		return .(width, height);
	}

	void ArrangeWidget(Widget widget, Rect bounds)
	{
		widget.Bounds = bounds;

		let layout = widget.GetComponent<LayoutComponent>();

		if (layout == null)
		    return;

		layout.Arrange(widget, bounds);

		let children = widget.GetComponent<ChildrenComponent>();

		if (children == null)
		    return;

		for (let child in children.Items)
		{
		    /*let childSize = MeasureWidget(
		        child,
		        .(child.Bounds.Width, child.Bounds.Height)
		    );*/

		    ArrangeWidget(child, child.Bounds);
		}
	}
}