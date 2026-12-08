using System;
namespace WordUI;

[Component("Slider")]
class SliderComponent {}

extension SliderComponent: UpdateableComponent
{
	float* ValuePtr() { let p = GetProperty<RefProperty>(); return p == null ? null : (float*)(void*)p.Value; }
	float MinOf()     { let p = GetProperty<MinProperty>();  return p == null ? 0f : p.Value; }
	float MaxOf()     { let p = GetProperty<MaxProperty>();  return p == null ? 1f : p.Value; }
	float StepOf()    { let p = GetProperty<StepProperty>(); return p == null ? 0f : p.Value; }

	public void Update(Widget owner)
	{
		if (!App.Instance.IsActive(owner.Id, .Pressed)) return;

		var ptr = ValuePtr();

		if (ptr == null)
		{	
			return;
		}

		let pointer = App.Instance.GetPointerInput();
		let bounds = owner.Bounds;

		let t = Math.Clamp((pointer.X - bounds.X) / bounds.Width, 0, 1);
		let raw = MinOf() + t * (MaxOf() - MinOf());

		*(ptr) = Snap(raw);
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