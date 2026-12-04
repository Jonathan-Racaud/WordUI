using System;
using System.Reflection;

namespace WordUI;

enum UIStackItem: IDisposable
{
	case Str(StringView);
	case Int(int);
	case Float(float);
	case Bool(bool);
	case Widget(Widget);
	case Property(TypeId, Variant[] parameters);
	case Behavior(TypeId);
	case Mark(StringView);
	case None;

	public void Dispose()
	{
		switch (this)
		{
		/*case .Widget(let p0): delete p0;*/
		/*case .Property(let p0): delete p0;*/
		/*case .Behavior(let p0): delete p0;*/
		default: break;
		}
	}
}