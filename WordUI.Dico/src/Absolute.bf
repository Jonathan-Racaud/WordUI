using System;

using static WordUI.WordUI;

namespace WordUI.Dico;

static
{
	const String absoluteName = "Absolute";

	public static void _Absolute() => Push(.Open(absoluteName, true));
	public static void Absolute_()
	{
		Push(.Widget(absoluteName));
		Push(.Component("Absolute", => AbsoluteLayout.Ctor));
		Push(.Close(absoluteName, true));
	}

	public static void Absolute(delegate void() body) { _Absolute(); body(); Absolute_(); }
}