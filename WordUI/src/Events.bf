using System;
namespace WordUI;

extension WordUI
{
	public static void On(EventFlags event, delegate void() handler)
	{
		StringView name;

		switch (event)
		{
		case .Hovered: name = "Hovered";
		case .Focused: name = "Focused";
		case .Pressed: name = "Pressed";
		case .Dragged: name = "Dragged";
		case .Clicked: name = "Clicked";
		case .None: return;
		}

		let id = CurrentWidgetId;

		if (App.Instance != null && App.Instance.IsActive(id, event))
		{
			Push(.Open(name, false));
			handler();
			Push(.Close(name, false));
		}

		RestoreCurrentWidgetId(id);
	}

	public static void Hovered(delegate void() handler) => On(.Hovered, handler);
	public static void Focused(delegate void() handler) => On(.Focused, handler);
	public static void Pressed(delegate void() handler) => On(.Pressed, handler);
	public static void Clicked(delegate void() handler) => On(.Clicked, handler);
	public static void Dragged(delegate void() handler) => On(.Dragged, handler);
}