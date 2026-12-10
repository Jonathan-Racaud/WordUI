using System;
using System.Reflection;

namespace WordUI;

public typealias PropertyCtor = function Object(Variant);
public typealias ComponentCtor = function Object();

/**
Represent the different operations that will lead to the final UI tree.
Those operations are at the core of what the WordUI framework tries to be.
They are recorded in an `OpStack` that is used to perform UI diffing without requiring heavy heap allocation at that stage.
*/
enum Op: IDisposable
{
	case Value(Variant);
	case Widget(StringView);
	case Property(PropertyCtor);
	case Component(StringView, ComponentCtor);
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