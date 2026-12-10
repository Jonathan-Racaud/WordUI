namespace WordUI;

/**
This class mimics the framebuffer ideas found in graphics library and context so the framework always have access to the last two
recorded `OpStack` while using a third one to record the new one.
*/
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