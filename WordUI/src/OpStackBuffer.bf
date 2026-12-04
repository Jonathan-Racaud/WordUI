namespace WordUI;

class OPStackBuffer
{
	OpStack stackA = new .() ~ delete _;
	OpStack stackB = new .() ~ delete _;
	OpStack stackC = new .() ~ delete _;

	public OpStack Current { get; private set; }

	public this()
	{
		Current = stackA;
	}

	public void Advance()
	{
		if (Current == stackA)
		{
			Current = stackB;
		}
		else if (Current == stackB)
		{
			Current = stackC;
		}
		else if (Current == stackC)
		{
			Current = stackA;
		}
	}
}