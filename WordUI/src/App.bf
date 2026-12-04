using System;
using System.Diagnostics;
namespace WordUI;

public abstract class App
{
	public static App Instance;

	public Dimension Dimensions { get; protected set; }
	public IPainter Painter ~ delete _;

	Widget root;
	LayoutEngine layoutEngine = new .() ~ delete _;

	UIStack currentFrameStack;
	UIStack lastFrameStack = null;

	public abstract void Run();
	public abstract void UI();
	public abstract void Resize();

	public this()
	{
		App.Instance = this;
	}

	public ~this()
	{
		if (App.Instance == this)
		{
			App.Instance = null;
		}

		currentFrameStack.Clear();
	}

	protected void RunUI()
	{
		BuildUIStack();

		if (IsNewUI())
		{
			//BuildUITree();
			//LayoutUITree();

			Console.WriteLine("New UI");
		}

		/*RenderUITree();*/

		lastFrameStack = currentFrameStack;
	}

	protected bool IsNewUI()
	{
		if (lastFrameStack == null)
		{
			return true;
		}

		if (lastFrameStack.Count != currentFrameStack.Count)
		{
			return true;
		}

		for (let i in 0..<currentFrameStack.Count)
		{
			let lastElem = lastFrameStack.At(i);
			let currentElem = currentFrameStack.At(i);

			if (lastElem case .Widget(let a) && currentElem case .Widget(let b))
			{
				if (a != b) return true;
			}
		}

		return false;
	}

	protected void BuildUIStack()
	{
		WordUI.Begin();
		UI();
		currentFrameStack = WordUI.End();
	}

	protected void BuildUITree()
	{

	}

	protected void LayoutUITree()
	{
		layoutEngine.Run(root, .(0, 0, Dimensions.Width, Dimensions.Height));
	}

	protected void RenderUITree()
	{
		if (Painter == null)
		{
			Fail!("Cannot render UI without a painter.");
		}

		DrawWidget(root);
	}

	void DrawWidget(Widget widget)
	{
		for (let component in widget.Components)
		{
			if (component is DrawableComponent)
			{
				let drawable = (component as DrawableComponent);

				drawable.DrawBackground(Painter, widget, widget.Bounds);
				drawable.DrawContent(Painter, widget, widget.Bounds);
				drawable.DrawForeground(Painter, widget, widget.Bounds);
			}
		}

		let children = widget.GetComponent<Children>();
		if (children != null)
		{
			for (let child in children.Items)
			{
				DrawWidget(child);
			}
		}
	}
}