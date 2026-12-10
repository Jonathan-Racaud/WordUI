using System;
namespace WordUI;

/**
Represents an item in the final UI Stack used to construct the UI Tree that will be later be rendered.
Those items are meant to be built from the operations defined in the `Op` enum.
*/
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