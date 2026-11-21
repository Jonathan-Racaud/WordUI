using System;
using System.Collections;

namespace WordUI;

public interface Component
{
	public void Describe(String outStr);
}

public interface DrawableComponent: Component
{
	public void DrawBackground(IPainter painter, Widget widget, Rect bounds);
	public void DrawContent(IPainter painter, Widget widget, Rect bounds);
	public void DrawForeground(IPainter painter, Widget widget, Rect bounds);
}

public interface MeasurableComponent: Component
{
	public Size Measure(Widget owner, Size constraints);
}

public interface LayoutComponent: MeasurableComponent
{
	public void Arrange(Widget owner, Rect bounds);
}

public class Children : Component
{
	public List<Widget> Items;

	public void Describe(String outStr) => NOP!();
}