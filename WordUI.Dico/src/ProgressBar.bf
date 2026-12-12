using System;

using static WordUI.WordUI;

namespace WordUI.Dico;

static
{
	public static void ProgressBar(float progress)
	{
		Push(.Widget("ProgressBar"));
		Background(scope () => { Colour(.(128, 128, 128)); Radius(3); });
		Bar(scope () => { Colour(.Green); Radius(3); });
		Progress(progress);
		Width(.Fixed(200f));
		Height(.Fixed(12f));
	}
}
