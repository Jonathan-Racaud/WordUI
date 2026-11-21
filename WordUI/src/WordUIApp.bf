using System;
namespace WordUI;

public abstract class WordUIApp
{
	public static WordUIApp Instance;

	public IPainter Painter ~ delete _;

	UIBuilder uiBuilder = new .() ~ delete _;

	public abstract void Run();
	public abstract void UI();

	public this()
	{
		WordUIApp.Instance = this;
		UI = new .(this);
	}

	public ~this()
	{
		if (WordUIApp.Instance == this)
		{
			WordUIApp.Instance = null;
		}
	}

	protected void RunUI()
	{
		BuildUI();
		LayoutUI();
		RenderUI();
	}

	protected void BuildUI()
	{
		uiBuilder.Begin();
		UI();
		uiBuilder.End();
	}

	protected void LayoutUI()
	{

	}

	protected void RenderUI()
	{
		UI.PrintStack();

		if (uiBuilder.Peek() case .Widget(let w))
		{
			DumpTree(w);
		}
	}
}
