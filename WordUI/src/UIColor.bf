using System;

namespace WordUI;

public struct Couleur
{
	public uint8 R, G, B, A;

	public this(uint8 r, uint8 g, uint8 b, uint8 a = 255)
	{
		R = r; G = g; B = b; A = a;
	}

	[Commutable]
	public static bool operator==(Couleur a, Couleur b)
	{
		return a.R == b.R && a.G == b.G && a.B == b.B && a.A == b.A;
	}

	// Component-wise linear interpolation. t is clamped to [0,1] by the caller
	// (the easing curve already maps into that range). Used by the draw-time
	// resolver to blend a base color toward an animated target.
	public static Couleur Lerp(Couleur a, Couleur b, float t)
	{
		uint8 lerp(uint8 x, uint8 y)
		{
			return (uint8)(x + (int)((y - x) * t));
		}
		return .(lerp(a.R, b.R), lerp(a.G, b.G), lerp(a.B, b.B), lerp(a.A, b.A));
	}

	public override void ToString(String buf)
	{
		buf.AppendF("#{:X2}{:X2}{:X2}{:X2}", R, G, B, A);
	}
}

extension Couleur
{
	public static readonly Couleur Black = .(0, 0, 0);
	public static readonly Couleur White = .(255, 255, 255);
	public static readonly Couleur Red = .(255, 0, 0);
	public static readonly Couleur Green = .(0, 255, 0);
	public static readonly Couleur Blue = .(0, 0, 255);
}