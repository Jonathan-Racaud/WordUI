using System;
using WordUI.Components;

namespace WordUI;

extension WordUI
{
	public static void _HStack() => Push(.Open("HStack", true));
	public static void HStack_()
	{
		Push(.Widget("HStack"));
		Value(Orientation.Horizontal);
		Push(.Property(=> OrientationProperty.Ctor));
		Push(.Component("Stack", => StackLayout.Ctor));
		Push(.Close("HStack", true));
	}

	public static void HStack(delegate void() body) { _HStack(); body(); HStack_(); }

	public static void _VStack() => Push(.Open("VStack", true));
	public static void VStack_()
	{
		Push(.Widget("VStack"));
		Value(Orientation.Vertical);
		Push(.Property(=> OrientationProperty.Ctor));
		Push(.Component("Stack", => StackLayout.Ctor));
		Push(.Close("VStack", true));
	}

	public static void VStack(delegate void() body) { _VStack(); body(); VStack_(); }
}