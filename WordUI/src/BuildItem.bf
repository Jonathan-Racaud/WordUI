using System;
namespace WordUI;

enum BuildItem: IDisposable
{
	case Widget(Widget);
	case Mark(StringView);
	case Value(Variant);
	case None;

	public void Dispose()
	{
		if (this case .Widget(let w))
		{
			delete w;
		}
	}
}