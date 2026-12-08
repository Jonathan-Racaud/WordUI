using System;
using System.Collections;

namespace WordUI;

public interface Component
{
	public static Object Ctor();
	public void AttachProperty(Property property);
	public void SetOwner(Widget widget);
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

public interface UpdateableComponent: Component
{
	public void Update(Widget owner);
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

			System.Collections.List<Property> Properties = new .() ~ DeleteContainerAndItems!(_);
			Widget owner = null;

			public T GetProperty<T>() where T: Property
			{{
				for (let p in Properties)
				{{
					if (p.GetType() == typeof(T))
					{{
						return (T)p;
					}}
				}}

				if (owner != null)
				{{
					return owner.GetProperty<T>();
				}}

				return default;
			}}

			public void AttachProperty(Property property)
			{{
				for (let i in 0..<Properties.Count)
				{{
					var existing = Properties[i];
	
					if (existing.GetType() == property.GetType())
					{{
						delete existing;
						Properties[i] = property;
						return;
					}}
				}}

				Properties.Add(property);
			}}

			public void SetOwner(Widget widget)
			{{
				owner = widget;
			}}

			public void Describe(String outStr)
			{{
				outStr.Set(scope $"<{typeName}>");
			}}
		""";

		Compiler.EmitTypeBody(type, body);
	}
}