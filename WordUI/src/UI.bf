using System;
using System.Collections;
using System.Diagnostics;
namespace WordUI;

/// Public interface for users to build UI.
/// Receives the extension that builds the UI vocabulary.
public class WordUI
{
	UIBuilder uiBuilder;
	BumpAllocator alloc;

	public this(WordUIApp instance)
	{
		uiBuilder = instance.[Friend]uiBuilder;
		alloc = instance.[Friend]uiBuilder.[Friend]stackAlloc;
	}

	public void Push(UIStackItem item) => uiBuilder.Push(item);
	public UIStackItem Pop() => uiBuilder.Pop();
	public UIStackItem Peek() => uiBuilder.Peek();

	public void Str(StringView s) => Push(.Str(s));
	public void Number(int v) => Push(.Int(v));
	public void Number(float v) => Push(.Float(v));
	public void Bool(bool v) => Push(.Bool(v));
	public void Widget(Widget w) => Push(.Widget(w));

	public StringView PopStr() => uiBuilder.PopStr();
	public int PopInt() => uiBuilder.PopInt();
	public float PopFloat() => uiBuilder.PopFloat();
	public bool PopBool() => uiBuilder.PopBool();
	public Widget PopWidget() => uiBuilder.PopWidget();

	public Widget CreateWidget(StringView name) => uiBuilder.CreateWidget(name);
	public Widget Top() => uiBuilder.Top();
	public T GetActiveComponent<T>() where T: Component => uiBuilder.GetActiveComponent<T>();
	public void OpenContainer(String name) => uiBuilder.OpenContainer(name);
	public void CloseContainer(String name) => uiBuilder.CloseContainer(name);
	public void BuildContainer(String name, delegate void() build) => uiBuilder.BuildContainer(name, build);
	public void OpenComponentScope(Component c) => uiBuilder.OpenComponentScope(c);
	public void CloseComponentScope() => uiBuilder.CloseComponentScope();
	public void ConfigureComponent<T>(T c, delegate void() configure) where T: Component => uiBuilder.ConfigureComponent(c, configure);
	public void Attach(Component c) => uiBuilder.Attach(c);
	public void Attach(Property p) => uiBuilder.Attach(p);
	public void Attach(Behavior b) => uiBuilder.Attach(b);
}

static
{
	public static WordUI UI ~ delete _;
}