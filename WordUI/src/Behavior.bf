using System;

namespace WordUI;

public abstract class Behavior
{
	// Contributes this behavior's detail to the tree dump. Append nothing to
	// stay silent (e.g. when all fields hold default values).
	public virtual void Describe(String buf) {}
}