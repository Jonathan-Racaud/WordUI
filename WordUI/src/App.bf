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

	OpStack currentFrameStack;
	OpStack lastFrameStack = null;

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
		delete root;
	}

	protected void RunUI()
	{
		RecordUIStack();

		if (IsNewUI())
		{
			delete root;
			root = WordUI.Build(currentFrameStack);
			layoutEngine.Run(root, .(0, 0, Dimensions.Width, Dimensions.Height));
		}

		RenderUI();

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

			/*if (lastElem case .Obj(let a) && currentElem case .Obj(let b))
			{
				if (a.GetType() != b.GetType())
				{
					return true;
				}
			}*/

			if ((lastElem case .Value(let a) && currentElem case .Value(let b)))
			{
				if (a.VariantType == typeof(StringView) && b.VariantType == typeof(StringView))
				{
					let aVal = a.Get<StringView>();
					let bVal = b.Get<StringView>();

					if (!aVal.Equals(bVal))
					{
						return true;
					}
				}
				else if (a.VariantType == typeof(String) && b.VariantType == typeof(String))
				{
					let aVal = a.Get<String>();
					let bVal = b.Get<String>();

					if (!aVal.Equals(bVal))
					{
						return true;
					}
				}
				else if (a != b)
				{
					return true;
				}
			}
			else if (lastElem != currentElem)
			{
				return true;
			}
		}

		return false;
	}

	protected void RecordUIStack()
	{
		WordUI.BeginRecord();
		UI();
		currentFrameStack = WordUI.EndRecord();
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
		for (let component in widget.Components.Values)
		{
			if (component is DrawableComponent)
			{
				let drawable = (component as DrawableComponent);

				drawable.DrawBackground(Painter, widget, widget.Bounds);
				drawable.DrawContent(Painter, widget, widget.Bounds);
				drawable.DrawForeground(Painter, widget, widget.Bounds);
			}
		}

		let children = widget.GetComponent<ChildrenComponent>();
		if (children != null)
		{
			for (let child in children.Items)
			{
				DrawWidget(child);
			}
		}
	}
}