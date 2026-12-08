using System;
namespace WordUI;

enum EventFlags
{
	None = 0,
	Focused = 1 << 0,
	Hovered = 1 << 1,
	Pressed = 1 << 2,
	Dragged = 1 << 3,
	Clicked = 1 << 4
}