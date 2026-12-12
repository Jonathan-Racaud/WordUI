using System;
namespace WordUI;

[Property<float>("Step")]
class StepProperty
{
}

extension WordUI
{
	public static void Step(float min)
	{
		Value(min);
		Push(.Property(=> StepProperty.Ctor));
	}
}