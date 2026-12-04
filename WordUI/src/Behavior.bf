using System;

namespace WordUI;

public interface Behavior
{
	public static Object Ctor();
	public void Describe(String buf);
}