using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
{
	const String absoluteName = "Absolute";

	public static void _Absolute() => OpenContainer(absoluteName);
	public static void Absolute_()
	{
		CreateWidget(absoluteName);
		Attach(new:alloc AbsoluteLayout());
		CloseContainer(absoluteName);
	}

	public static void Absolute(delegate void() body) { _Absolute(); body(); Absolute_(); }
}