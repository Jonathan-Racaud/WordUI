using System;
using System.Reflection;

namespace WordUI;

public typealias PropertyCtor = function Object(Variant);
public typealias ComponentCtor = function Object();
public typealias BehaviorCtor = function Object();

enum Op: IDisposable
{
	case Obj(Object);
	case Value(Variant);
	case Widget(StringView);
	case Property(PropertyCtor);
	case Component(ComponentCtor);
	case Behavior(BehaviorCtor);
	case Open(StringView);
	case Close(StringView);
	case None;

	public void Dispose()
	{
		if (this case .Value(var v))
		{
			v.Dispose();
		}
		else if (this case .Obj(let s))
		{
			delete s;
		}
	}
}