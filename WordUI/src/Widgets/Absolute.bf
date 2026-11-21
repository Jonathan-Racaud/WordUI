using System;
using WordUI.Components;
namespace WordUI;

extension WordUI
{
	const String absoluteName = "Absolute";

	public void _Absolute() => OpenContainer(absoluteName);
	public void Absolute_()
	{
		CreateWidget(absoluteName);
		Attach(new:alloc AbsoluteLayout());
		CloseContainer(absoluteName);
	}

	public void Absolute(delegate void() body) { _Absolute(); body(); Absolute_(); }
}