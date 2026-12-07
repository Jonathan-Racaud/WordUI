using System;

namespace WordUI;

extension WordUI
{
	public static void Pressed(delegate void() body)
	{
	    let id = CurrentWidgetId;
	    if (App.Instance != null && App.Instance.IsActive(id, .Pressed))
	    {
	        Push(.Open("Pressed", false));
	        body();
	        Push(.Close("Pressed", false));
	    }
	    RestoreCurrentWidgetId(id);
	}
}