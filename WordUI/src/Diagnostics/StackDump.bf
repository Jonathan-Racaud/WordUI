using System;

namespace WordUI;

extension WordUI
{
	// Factor's `.s`: dump the stack, top last.
	public void PrintStack()
	{
		/*Console.WriteLine("--- stack ({} items, top last) ---", StackCount);*/
		Console.WriteLine("--- UI Stack Dump ---");
		while (true)
		{
			let item = Pop();

			if (item case .None)
			{
				return;
			}

			Console.WriteLine(scope $"{item.ToString(..scope .())}");
		}
	}
}
