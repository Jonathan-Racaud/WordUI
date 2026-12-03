using System;
using System.Diagnostics;

namespace WordUI;

extension WordUI
{
	// Factor's `.s`: dump the stack, top last.
	public static void PrintStack()
	{
		/*Console.WriteLine("--- stack ({} items, top last) ---", StackCount);*/
		Console.WriteLine("--- UI Stack Dump ---");
		Debug.WriteLine("--- UI Stack Dump ---");
		while (true)
		{
			let item = Peek();

			if (item case .None)
			{
				return;
			}

			Console.WriteLine(scope $"{item.ToString(..scope .())}");
			Debug.WriteLine(scope $"{item.ToString(..scope .())}");
		}
	}
}
