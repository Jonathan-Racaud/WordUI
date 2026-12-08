using System;
using System.Diagnostics;
using System.Reflection;

namespace WordUI;

public interface Property
{
	public static Object Ctor(Variant v);
	public void Describe(String buf);
}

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