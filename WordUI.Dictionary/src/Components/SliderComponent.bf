using System;
namespace WordUI;

[Component("Slider")]
class SliderComponent: UpdateableComponent
{
	Ptr   ValuePtr() => GetProperty<MutableProperty>()?.Value ?? .Null;
	float MinOf()    => GetProperty<MinProperty>()?.Value ?? 0;
	float MaxOf()    => GetProperty<MaxProperty>()?.Value ?? 1;
	float StepOf()   => GetProperty<StepProperty>()?.Value ?? 0;

	public void Update(Widget owner)
	{
		if (!App.Instance.IsActive(owner.Id, .Pressed)) return;

		var ptr = ValuePtr();

		if (ptr.IsNull)
		{
			return;
		}

		if (ptr.Not<float>() && ptr.Not<int>())
		{
			return;
		}

		let pointer = App.Instance.GetPointerInput();
		let bounds = owner.Bounds;
		let orientation = GetProperty<OrientationProperty>()?.Value ?? .Horizontal;

		let t = orientation == .Horizontal
			? Math.Clamp((pointer.X - bounds.X) / bounds.Width, 0, 1)
			: Math.Clamp(1 - (pointer.Y - bounds.Y) / bounds.Height, 0, 1);

		let raw = MinOf() + t * (MaxOf() - MinOf());

		if (ptr.Is<float>())
		{
			ptr.Set<float>(Snap(raw));
		}
		else
		{
			ptr.Set<int>((.)Snap(raw));
		}
	}

	float Snap(float raw)
	{
		var raw;

		let min = MinOf();
		let max = MaxOf();
		let step = StepOf();

		raw = Math.Clamp(raw, min, max);

		return step <= 0 ? raw : Math.Clamp(min + Math.Round((raw - min) / step) * step, min, max);
	}
}