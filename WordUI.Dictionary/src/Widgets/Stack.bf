using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
{
	const String stackName = "Stack";

	public static void _HStack() => OpenContainer(stackName);
	public static void HStack_()
	{
		CreateWidget(stackName);
		Attach(new:alloc StackLayout());
		Orientation(.Horizontal);
		CloseContainer(stackName);
	}

	public static void HStack(delegate void() body) { _HStack(); body(); HStack_(); }

	public static void _VStack() => OpenContainer(stackName);
	public static void VStack_()
	{
		CreateWidget(stackName);
		Attach(new:alloc StackLayout());
		Orientation(.Vertical);
		CloseContainer(stackName);
	}

	public static void VStack(delegate void() body) { _VStack(); body(); VStack_(); }
}