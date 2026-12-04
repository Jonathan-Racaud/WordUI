using System;
using System.Collections;

namespace WordUI;

public interface Component
{
	public static Object Ctor();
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
	public Dimension Measure(Widget owner, Dimension constraints);
}

public interface LayoutComponent: MeasurableComponent
{
	public void Arrange(Widget owner, Rect bounds);
}

[Component("Children")]
public class ChildrenComponent
{
	public List<Widget> Items ~ DeleteContainerAndItems!(_);
}

[AttributeUsage(.Class)]
public struct ComponentAttribute: Attribute, IOnTypeInit,
	this(StringView ComponentName)
{
	[Comptime]
	public void OnTypeInit(Type type, Self* prev)
	{
		Compiler.EmitAddInterface(type, typeof(Component));

		let typeName = type.GetName(..scope .());

		let body = scope $"""
			public static Object Ctor() {{ return new {typeName}(); }}

			public void Describe(String outStr)
			{{
				outStr.Set(scope $"<{typeName}>");
			}}
		""";

		Compiler.EmitTypeBody(type, body);
	}
}