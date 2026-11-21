using System;

namespace WordUI;

enum UIStackItem
{
	case Str(StringView);
	case Int(int);
	case Float(float);
	case Bool(bool);
	case Widget(Widget);
	case Mark(StringView);
	case None;
}