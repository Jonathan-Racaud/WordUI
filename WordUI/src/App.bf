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
	}

	protected void RunUI()
	{
		BuildUI();
		LayoutUI();
		RenderUI();
	}

	protected void BuildUI()
	{
		root = null;
		WordUI.Begin();
		UI();
		root = WordUI.End();
	}

	protected void LayoutUI()
	{
		layoutEngine.Run(root, .(0, 0, Dimensions.Width, Dimensions.Height));
	}

	protected void RenderUI()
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
				(component as DrawableComponent).DrawBackground(Painter, widget, widget.Bounds);
				(component as DrawableComponent).DrawContent(Painter, widget, widget.Bounds);
				(component as DrawableComponent).DrawForeground(Painter, widget, widget.Bounds);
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