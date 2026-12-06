using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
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