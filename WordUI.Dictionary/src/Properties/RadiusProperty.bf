using System;
namespace WordUI;

[Property<int>("Radius")]
class RadiusProperty {}

extension WordUI
{
	[WordFor<RadiusProperty>]
	public static void Radius(int value) {}
}