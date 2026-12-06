using System;
using System.Reflection;

namespace WordUI;

public typealias PropertyCtor = function Object(Variant);
public typealias ComponentCtor = function Object();
public typealias BehaviorCtor = function Object();

enum Op: IDisposable
{
	case Value(Variant);
	case Widget(StringView);
	case Property(PropertyCtor);
	case Component(StringView, ComponentCtor);
	case Behavior(BehaviorCtor);
	case Open(StringView, bool isContainer);
	case Close(StringView, bool isContainer);
	case OpenComponent(StringView, ComponentCtor);
	case CloseComponent(StringView);
	case None;

	public void Dispose()
	{
		if (this case .Value(var v))
		{
			v.Dispose();
		}
		/*else if (this case .Obj(let s))
		{
			delete s;
		}*/
	}
}