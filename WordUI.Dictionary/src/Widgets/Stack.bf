using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
{
	public static void _HStack() => OpenContainer("HStack");
	public static void HStack_()
	{
		CreateWidget("HStack");
		Attach(new StackLayout());
		Orientation(.Horizontal);
		CloseContainer("HStack");
	}

	public static void HStack(delegate void() body) { _HStack(); body(); HStack_(); }

	public static void _VStack() => OpenContainer("VStack");
	public static void VStack_()
	{
		CreateWidget("VStack");
		Attach(new StackLayout());
		Orientation(.Vertical);
		CloseContainer("VStack");
	}

	public static void VStack(delegate void() body) { _VStack(); body(); VStack_(); }
}