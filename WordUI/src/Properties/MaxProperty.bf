using System;
namespace WordUI;

[Property<float>("Max")]
class MaxProperty
{
}

extension WordUI
{
	public static void Max(float min)
	{
		Value(min);
		Push(.Property(=> MaxProperty.Ctor));
	}
}