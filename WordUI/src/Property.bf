using System;
using System.Diagnostics;
using System.Reflection;

namespace WordUI;

/**
Wraps whatever primitive (int, float, bool, etc) or struct/class that represent the property of a widget or component.
This interface is meant to be used indirectly through the `PropertyAttribute` which emits code at compile-time to reduce having to write boilerplate code.

For Widget designers: You want to define properties that are generic enough to be used by multiple components/widgets instead of defining a specific one.
In most other UI frameworks a Label, Button and other UI element might have been defined as an object which repeat having a Color field. In WordUI this is not the case,
instead we attach a common ColorProperty to either the Widget or the Component that needs it so only one ColorProperty needs to ever be defined.
You should follow this paradigm when designing your properties and components.
*/
public interface Property
{
	/**
	Due to how WordUI works, properties help in knowing if a UI tree needs rebuilding or not, but to avoid having to constantly instantiate
	them, their creation is deferred through the use of this static `Ctor` method.
	*/
	public static Object Ctor(Variant v);

	/**
	Meant to provide a String representation of the component to be used for debugging purposes such as UI tree dumps.
	*/
	public void Describe(String buf);
}

/**
This attribute helps in reducing the amount of boilerplate code needed to use the `Property` interface by generating it at compile-time.
It automatically implements the `Property` interface for the classes marked `[Property<Type>("PropertyName")]`.

It exists as well a `PropertyStringAttribute` and `PropertyObjectAttribute` to help with specific use cases regarding those types.
*/
[AttributeUsage(.Class)]
public struct PropertyAttribute<T>: Attribute, IOnTypeInit,
	this(StringView PropertyName)
{
	[Comptime]
	public void OnTypeInit(Type type, Self* prev)
	{
		Compiler.EmitAddInterface(type, typeof(Property));

		let typeName = type.GetName(..scope .());
		let genericTypeName = typeof(T).GetName(..scope .());

		let ctorParam = typeof(T) == typeof(Variant) ? "v" : scope $"v.Get<{genericTypeName}>()";

		let destructor = scope $"""
		public ~this()
			{{
				delete Value;
			}}
		""";

		let body = scope $"""
			public {genericTypeName} Value;

			public this({genericTypeName} value)
			{{
				Value = value;
			}}

			{typeof(T).IsObject ? destructor : "public ~this() {}"}

			public static Object Ctor(Variant v) {{ return new {typeName}({ctorParam}); }}

			public void Describe(String outStr)
			{{
				outStr.Set(scope $"<{PropertyName} Value={{Value}}>");
			}}
		""";

		Compiler.EmitTypeBody(type, body);
	}
}

/**
String specific variant of the `PropertyAttribute` that manages a copy of the wrapped String.
*/
[AttributeUsage(.Class)]
public struct PropertyStringAttribute: Attribute, IOnTypeInit,
	this(StringView PropertyName)
{
	[Comptime]
	public void OnTypeInit(Type type, Self* prev)
	{
		Compiler.EmitAddInterface(type, typeof(Property));

		let typeName = type.GetName(..scope .());

		let body = scope $"""
			private String _value = new .() ~ delete _;
			public String Value
			{{
				get => _value;
				set
				{{
					_value.Set(value);
				}}
			}}

			public this(String value)
			{{
				Value = value;
			}}

			public static Object Ctor(Variant v) {{ return new {typeName}(v.Get<String>()); }}

			public void Describe(String outStr)
			{{
				outStr.Set(scope $"<{PropertyName} Value={{Value}}>");
			}}
		""";

		Compiler.EmitTypeBody(type, body);
	}
}

/**
Object (reference types) specific variant of the `PropertyAttribute` that manages a copy of the wrapped object.
*/
[AttributeUsage(.Class)]
public struct PropertyObjectAttribute<T>: Attribute, IOnTypeInit,
	this(StringView PropertyName)
{
	[Comptime]
	public void OnTypeInit(Type type, Self* prev)
	{
		Compiler.EmitAddInterface(type, typeof(Property));

		let typeName = type.GetName(..scope .());
		let genericTypeName = typeof(T).GetName(..scope .());

		let body = scope $"""
			public {genericTypeName} Value ~ delete _;

			public this({genericTypeName} value)
			{{
				Value = value;
			}}

			public static Object Ctor(Variant v) {{ return new {typeName}(v.Get<Object>()); }}

			public void Describe(String outStr)
			{{
				outStr.Set(scope $"<{PropertyName} Value={{Value}}>");
			}}
		""";

		Compiler.EmitTypeBody(type, body);
	}
}

[Property<Ptr>("MutableProperty")]
class MutableProperty {}

extension WordUI
{
	public static void Mutable(Ptr ptr)
	{
		Value(ptr);
		Push(.Property(=> MutableProperty.Ctor));
	}
}