using System;
namespace WordUI;

[Property<float>("Progress")]
class ProgressProperty
{
}

extension WordUI
{
	public static void Progress(float value)
	{
		Value(value);
		Push(.Property(=> ProgressProperty.Ctor));
	}
}