using System;
using System.Collections;
namespace WordUI;

class IDScope
{
	public uint64 Path;
	public uint64 Name;
	public bool IsClaimed;
	public Dictionary<uint64, int> Counters = new .() ~ delete _;
}

/**
Tracks widgets using deterministic and stable IDs across frames. Also assigns the next available ID to a widget.
*/
class WidgetIDTracker
{
	const uint64 Fnv1aPrime = 0x100000001B3UL;
	const uint64 Fnv1aOffsetBasis = 0xcbf29ce484222325;
	const uint8 IdComponentSeparator = 0xFF;

	List<IDScope> scopes = new .() ~ DeleteContainerAndItems!(_);
	IDScope root = new .() { Path = Fnv1aOffsetBasis } ~ delete _;

	uint64 CurrentPath => CurrentScope.Path;
	IDScope CurrentScope => (scopes.IsEmpty ? root : scopes.Back);

	// FNV-1a 64-bit hash of a bare name — used as the per-name counter key
	// and as the scope identity for claim/balance checks.
	static uint64 HashName(StringView name)
	{
		uint64 h = Fnv1aOffsetBasis;
		for (let b in name.RawChars)
		{
			h ^= (uint64)b;
			h *= Fnv1aPrime;
		}
		return h;
	}

	int NextIndex(uint64 nameHash)
	{
		let s = CurrentScope;
		let n = s.Counters.ContainsKey(nameHash) ? s.Counters[nameHash] : 0;
		s.Counters[nameHash] = n + 1;

		return n;
	}

	static uint64 Combine(uint64 parent, StringView name, int index)
	{
		// FNV-1a 64-bit over: parent | name bytes | 0xFF | index
		uint64 h = parent;
		for (let b in name.RawChars)
		{
			h ^= (uint64)b;
			h *= Fnv1aPrime;
		}

		h ^= IdComponentSeparator;
		h *= Fnv1aPrime;
		h ^= (uint64)(uint32)index;
		h *= Fnv1aPrime;

		return h;
	}

	public void OpenScope(StringView name)
	{
		// per-name counter in the PARENT scope → root/HStack_0, root/HStack_1
		let nameHash = HashName(name);
		let n = NextIndex(nameHash);

		let scop = new IDScope() { Path = Combine(CurrentPath, name, n), Name = nameHash };
		scopes.Add(scop);
	}

	public void CloseScope(StringView name)
	{
		if (scopes.Back.Name != HashName(name))
		{
			Fail!("(WidgetIDTracker)[ERROR]: Mismatched scope.");
		}

		delete scopes.PopBack();
	}

	public uint64 WidgetId(StringView name)
	{
		// Container claim: container word pushes Widget(name) AFTER Open(name)
		// and before Close(name). Children never share the container's name.
		let top = scopes.IsEmpty ? null : scopes.Back;
		let nameHash = HashName(name);
		if (top != null && !top.IsClaimed && top.Name == nameHash)
		{
			top.IsClaimed = true;
			return top.Path;                  // the container IS the scope
		}

		// Regular child: per-name counter in the current scope
		let n = NextIndex(nameHash);
		return Combine(CurrentPath, name, n);
	}

	public void Reset()
	{
		ClearAndDeleteItems!(scopes);
		root.Counters.Clear();
		root.IsClaimed = false;
	}
}
