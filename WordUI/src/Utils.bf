using System;
using System.Diagnostics;

namespace WordUI;

static
{
	static mixin Error(StringView message)
	{
		let error = scope $"(WordUI)[ERROR]: {message}";

		Console.Error.WriteLine(error);
		Debug.WriteLine(error);

		Fail!(error);
	}

	static mixin Fail(String message)
	{
		Runtime.FatalError(message);
	}
}