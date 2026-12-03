using System;
using System.Collections;
using System.Diagnostics;
namespace WordUI;

/// Public interface for users to build UI.
/// Receives the extension that builds the UI vocabulary.
/*public static class WordUI
{
	static UIBuilder uiBuilder;
	static BumpAllocator alloc;

	public static void Push(UIStackItem item) => uiBuilder.Push(item);
	public static UIStackItem Pop() => uiBuilder.Pop();
	public static UIStackItem Peek() => uiBuilder.Peek();

	public static void Str(StringView s) => Push(.Str(s));
	public static void Number(int v) => Push(.Int(v));
	public static void Number(float v) => Push(.Float(v));
	public static void Bool(bool v) => Push(.Bool(v));
	public static void Widget(Widget w) => Push(.Widget(w));

	public static StringView PopStr() => uiBuilder.PopStr();
	public static int PopInt() => uiBuilder.PopInt();
	public static float PopFloat() => uiBuilder.PopFloat();
	public static bool PopBool() => uiBuilder.PopBool();
	public static Widget PopWidget() => uiBuilder.PopWidget();

	public static Widget CreateWidget(StringView name) => uiBuilder.CreateWidget(name);
	public static Widget Top() => uiBuilder.Top();
	public static T GetActiveComponent<T>() where T: Component => uiBuilder.GetActiveComponent<T>();
	public static void OpenContainer(String name) => uiBuilder.OpenContainer(name);
	public static void CloseContainer(String name) => uiBuilder.CloseContainer(name);
	public static void BuildContainer(String name, delegate void() build) => uiBuilder.BuildContainer(name, build);
	public static void OpenComponentScope(Component c) => uiBuilder.OpenComponentScope(c);
	public static void CloseComponentScope() => uiBuilder.CloseComponentScope();
	public static void ConfigureComponent<T>(T c, delegate void() configure) where T: Component => uiBuilder.ConfigureComponent(c, configure);
	public static void Attach(Component c) => uiBuilder.Attach(c);
	public static void Attach(Property p) => uiBuilder.Attach(p);
	public static void Attach(Behavior b) => uiBuilder.Attach(b);
}*/