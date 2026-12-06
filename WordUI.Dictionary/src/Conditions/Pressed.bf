using System;

namespace WordUI;

extension WordUI
{
	public static void Pressed(delegate void() body)
	{
	    if (App.Instance != null && App.Instance.IsActive(CurrentWidgetId, .Pressed))
	    {
	        Push(.Open("Pressed", false));
	        body();
	        Push(.Close("Pressed", false));
	    }
	}
}