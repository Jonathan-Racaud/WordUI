using System;
namespace WordUI;

static class ProgressRange
{
	public static float MinOf(Widget w) => w.GetProperty<MinProperty>()?.Value ?? 0;
	public static float MaxOf(Widget w) => w.GetProperty<MaxProperty>()?.Value ?? 1;

	public static float ValueOf(Widget w)
	{
		let p = w.GetProperty<ProgressProperty>();
		if (p != null)
		{
			return p.Value;
		}

		let m = w.GetProperty<MutableProperty>();

		if (m == null)
		{
			return 0;
		}

		if (m.Value.Is<float>())
		{
			return *(m.Value.TryGet<float>());
		}

		if (m.Value.Is<int>())
		{
			return *(m.Value.TryGet<int>());
		}

		return 0;
	}

	public static float T(Widget w)
	{
		let min = MinOf(w);
		let max = MaxOf(w);
		if (max <= min)
			return 0;
		return Math.Clamp((ValueOf(w) - min) / (max - min), 0, 1);
	}
}
