using System;
using System.Collections;

namespace WordUI;

/**
Base interface for all things that act at the different UI stages: Layout, Drawing, Update.
This interface is meant to be used indirectly through the `ComponentAttribute` which emit code at compile time to reduce having to write boilerplate code.

For Widget designers: You usually want to define (if not already existing) components that are generic enough that they can be reused in multiple widgets
They should also be designed in ways that they reuse existing `Property` instead of having to define their own specific ones.
Once your component implemented you only need to push a function pointer to their Ctor() static method. The framework will then handle the creation and
management of the component, so you mostly only need be concerned about what the component is supposed to do.
*/
public interface Component
{
	/**
	Due to how WordUI works, components help in knowing if a UI tree needs rebuilding or not, but to avoid having to constantly instantiate
	components their creation is deferred through the use of this static `Ctor` method.
	*/ 
	public static Object Ctor();

	/**
	Components can attach properties that may not make sense for their owning widget to have or to allow the user to override them so they can influence how
	the component behave.

	For example a widget could have a ColorProperty and a BackgroundComponent could simply reuse it, however the user might want to temporarily override the
	default value that a word would have set. The user can do this by attaching its own ColorProperty to the component's property bag.
	*/
	public void AttachProperty(Property property);

	/**
	Retrieves a specific property of type T or a default value (usually null).
	First looking into the component's property bag, then it its owning widget's property bag.
	*/
	public T GetProperty<T>() where T: Property;

	public void SetOwner(Widget widget);

	/**
	Meant to provide a String representation of the component to be used for debugging purposes such as UI tree dumps.
	*/
	public void Describe(String outStr);
}

/**
This type of component are used at the Drawing stage of the WordUI framework. The framework also ensure that the different
methods of all `DrawableComponent` are called at the same level and in order. First all `DrawBackground` methods of all recorded components are called,
then `DrawContent` and finally `DrawForeground`.
*/
public interface DrawableComponent: Component
{
	public void DrawBackground(ICanvas canvas, Widget widget, Rect bounds);
	public void DrawContent(ICanvas canvas, Widget widget, Rect bounds);
	public void DrawForeground(ICanvas canvas, Widget widget, Rect bounds);
}

/**
Those components are used in the Layout stage to help with getting the dimensions the parent widget will have.
*/
public interface MeasurableComponent: Component
{
	public Dimension Measure(Widget owner, Dimension constraints);
}

/**
Like the `MeasureableComponent` those components are used at Layout time and are concerned about how a widget is arranged in a specific rectangular area on screen.
*/
public interface LayoutComponent: MeasurableComponent
{
	public void Arrange(Widget owner, Rect bounds);
}

/**
Those components are called during the Update stage and are the basis to the interaction mechanism in WordUI.
They are usually meant to use a `MutableProperty` that is given by the user and which usually represent an App state.
Thus, text inputs, sliders and other stateful UI elements should be implemented using the UpdateableComponent interface.
*/
public interface UpdateableComponent: Component
{
	public void Update(Widget owner);
}

/**
This component is the only component that the Core WordUI library knows about as it is a central piece of many basic components a UI framework should provide.
*/
[Component("Children")]
public class ChildrenComponent
{
	public List<Widget> Items ~ DeleteContainerAndItems!(_);
}

/**
This attribute helps in reducing the amount of boilerplate code needed to use the `Component` interface by generating it at compile-time.
It automatically implements the `Component` interface for the classes marked `[Component("ComponentName")]`.
The `ChildrenComponent` is an example on how to use this attribute and the resulting code it generates.
*/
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