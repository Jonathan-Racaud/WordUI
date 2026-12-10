using System;
using System.Collections;
using System.Diagnostics;

namespace WordUI;

public abstract class App
{
	public static App Instance;

	public Dimension Dimensions { get; protected set; }
	public IPainter Painter ~ delete _;
	public int DefaultFontSize = 24;

	Widget root = null;
	LayoutEngine layoutEngine = new .() ~ delete _;

	OpStack currentFrameStack = null;
	OpStack lastFrameStack = null;

	Dictionary<uint64, EventFlags> conditions = new .() ~ delete _;
	PointerInput lastPointer;
	uint64 pressedWidgetId;
	uint64 topHoveredId;
	float dragSlop = 10;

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

		if (currentFrameStack != null)
		{
			currentFrameStack.Clear();
		}

		if (root != null)
		{
			delete root;
		}
	}

	// Phase 1 - input -> data. Call this BEFORE the app renders its own scene so
	// bound values (slider, text input) are fresh for the scene and for the record
	// pass. Does no drawing.
	protected void UpdateUI()
	{
		ComputeEvents();

		if (root != null)
			UpdateWidgets(root);
	}

	// Phase 2 - record, build, layout and draw. Call this AFTER the app renders
	// its scene so the UI is drawn as a layer on top, reading the values written
	// by UpdateUI this same frame.
	protected void RenderUI()
	{
		RecordUIStack();

		if (IsNewUI())
		{
			delete root;

			if (currentFrameStack.Count == 0)
			{
				return;
			}

			root = WordUI.Build(currentFrameStack);
			layoutEngine.Run(root, .(0, 0, Dimensions.Width, Dimensions.Height));
		}

		DrawUI();

		lastFrameStack = currentFrameStack;
	}

	// Convenience for apps that don't interleave their own drawing: advances
	// input/data then renders the UI in one call, matching the old RunUI.
	protected void RunUI()
	{
		UpdateUI();
		RenderUI();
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
				else if (a.VariantType == typeof(Variant) && b.VariantType == typeof(Variant))
				{
					var aVal = a.Get<Variant>();
					var bVal = b.Get<Variant>();

					if (aVal.DataPtr != bVal.DataPtr)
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

	public bool IsActive(uint64 id, EventFlags flag)
	{
	    if (!conditions.ContainsKey(id))
	        return false;

		return conditions[id].HasFlag(flag);
	}

	protected void ComputeEvents()
	{
		conditions.Clear();

		if (root == null)
			return;

		let p = GetPointerInput();

		MarkHoveredWidget(root, p.X, p.Y);
		SetPressedClickedDragged(p);

		lastPointer = p;
	}

	protected void MarkHoveredWidget(Widget w, float x, float y)
	{
	    if (!Contains(w.Bounds, x, y))
	        return;

	    // ancestor is in the hit chain too — mark on the way down
	    SetCondition(w.Id, .Hovered);
		topHoveredId = w.Id;

	    let kids = w.GetComponent<ChildrenComponent>();
	    if (kids != null)
	    {
	        // last drawn is topmost → hit-test in reverse draw order
	        for (int i = kids.Items.Count - 1; i >= 0; i--)
	        {
	            let child = kids.Items[i];
	            if (Contains(child.Bounds, x, y))
	            {
	                MarkHoveredWidget(child, x, y);
	                return;   // stop at first (topmost) hit
	            }
	        }
	    }
	}

	protected void SetPressedClickedDragged(PointerInput currentPointer)
	{
		let down = currentPointer.IsDown;
		let wasDown = lastPointer.IsDown;

		if (down && !wasDown)
		{
			pressedWidgetId = topHoveredId;

			if (pressedWidgetId != 0)
			{
				SetCondition(pressedWidgetId, .Pressed);
				SetCondition(pressedWidgetId, .Focused);
			}
		}
		else if (!down && wasDown)
		{
			if (pressedWidgetId != 0)
			{
				if (topHoveredId == pressedWidgetId)
				{
					SetCondition(pressedWidgetId, .Clicked);
				}
				pressedWidgetId = 0;
			}
		}
		else if (down && pressedWidgetId != 0)
		{
			SetCondition(pressedWidgetId, .Pressed);

			let dX = currentPointer.X - lastPointer.X;
			let dY = currentPointer.Y - lastPointer.Y;

			if (dX*dX + dY*dY > dragSlop*dragSlop)
			{
				SetCondition(pressedWidgetId, .Dragged);
			}
		}
	}

	void SetCondition(uint64 id, EventFlags flag)
	{
	    EventFlags current = conditions.ContainsKey(id) ? conditions[id] : .None;
	    conditions[id] = current | flag;
	}

	static bool Contains(Rect r, float x, float y) => x >= r.X && x < r.Right && y >= r.Y && y < r.Bottom;

	protected void RecordUIStack()
	{
		WordUI.BeginRecord();
		UI();
		currentFrameStack = WordUI.EndRecord();
	}

	void DrawUI()
	{
		if (Painter == null)
		{
			Fail!("Cannot render UI without a painter.");
		}

		DrawWidget(root);
	}

	void DrawWidget(Widget widget)
	{
		if (root == null)
		{
			return;
		}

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

	void UpdateWidgets(Widget widget)
	{
		for (let c in widget.Components.Values)
		{
			if (c is UpdateableComponent)
			{
				(c as UpdateableComponent).Update(widget);
			}
		}

		let kids = widget.GetComponent<ChildrenComponent>();

		if (kids != null)
		{
			for (let k in kids.Items)
			{
				UpdateWidgets(k);
			}
		}
	}
}