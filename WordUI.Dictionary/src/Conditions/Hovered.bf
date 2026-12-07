using System;

namespace WordUI;

extension WordUI
{
	public static void Hovered(delegate void() body)
	{
	    let id = CurrentWidgetId;
	    if (App.Instance != null && App.Instance.IsActive(id, .Hovered))
	    {
	        Push(.Open("Hovered", false));
	        body();
	        Push(.Close("Hovered", false));
	    }
	    RestoreCurrentWidgetId(id);
	}
}