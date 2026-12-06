using System;

namespace WordUI;

extension WordUI
{
	public static void Hovered(delegate void() body)
	{
	    if (App.Instance != null && App.Instance.IsActive(CurrentWidgetId, .Hovered))
	    {
	        Push(.Open("Hovered", false));
	        body();
	        Push(.Close("Hovered", false));
	    }
	}
}