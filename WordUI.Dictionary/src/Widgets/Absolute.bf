using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
{
	const String absoluteName = "Absolute";

	public static void _Absolute() => Push(.Open(absoluteName));
	public static void Absolute_()
	{
		Push(.Widget(absoluteName));
		Push(.Component(=> AbsoluteLayout.Ctor));
		Push(.Close(absoluteName));
	}

	public static void Absolute(delegate void() body) { _Absolute(); body(); Absolute_(); }
}