using System;
using System.Collections;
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

	Dictionary<uint64, ConditionFlags> conditions = new .() ~ delete _;

	public abstract void Run();
	public abstract void UI();
	public abstract void Resize();
	public abstract PointerInput GetPointerInput();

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
		ComputeConditions();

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

	public bool IsActive(uint64 id, ConditionFlags flag)
	{
	    if (!conditions.ContainsKey(id))
	        return false;

		return conditions[id].HasFlag(flag);
	}

	protected void ComputeConditions()
	{
		conditions.Clear();

		if (root == null)
			return;

		let p = GetPointerInput();
		MarkHitChain(root, p.X, p.Y, p.IsDown);
	}

	protected void MarkHitChain(Widget w, float x, float y, bool down)
	{
	    if (!Contains(w.Bounds, x, y))
	        return;

	    // ancestor is in the hit chain too — mark on the way down
	    SetCondition(w.Id, .Hovered);
	    if (down)
		{
	        SetCondition(w.Id, .Pressed);
		}

	    let kids = w.GetComponent<ChildrenComponent>();
	    if (kids != null)
	    {
	        // last drawn is topmost → hit-test in reverse draw order
	        for (int i = kids.Items.Count - 1; i >= 0; i--)
	        {
	            let child = kids.Items[i];
	            if (Contains(child.Bounds, x, y))
	            {
	                MarkHitChain(child, x, y, down);
	                return;   // stop at first (topmost) hit
	            }
	        }
	    }
	}

	void SetCondition(uint64 id, ConditionFlags flag)
	{
	    ConditionFlags current = conditions.ContainsKey(id) ? conditions[id] : .None;
	    conditions[id] = current | flag;
	}

	static bool Contains(Rect r, float x, float y) => x >= r.X && x < r.Right && y >= r.Y && y < r.Bottom;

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
	            (component as DrawableComponent).DrawBackground(Painter, widget, widget.Bounds);
			}
		}

	    for (let component in widget.Components.Values)
		{
	        if (component is DrawableComponent)
			{
	            (component as DrawableComponent).DrawContent(Painter, widget, widget.Bounds);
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

	    for (let component in widget.Components.Values)
		{
	        if (component is DrawableComponent)
			{
	            (component as DrawableComponent).DrawForeground(Painter, widget, widget.Bounds);
			}
		}
	}
}