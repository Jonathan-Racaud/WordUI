using System;
using System.Collections;

namespace WordUI;

public sealed class Widget
{
	public String Name = new .() ~ delete _;
	public Rect Bounds;

	public List<Component> Components { get; private set; } ~ DeleteContainerAndItems!(_);
	public List<Property> Properties { get; private set; } ~ DeleteContainerAndItems!(_);
	public List<Behavior> Behaviors { get; private set; } ~ DeleteContainerAndItems!(_);

	public this(StringView name, List<Component> components, List<Property> properties, List<Behavior> behaviors)
	{
		Name.Set(name);
		Components = components;
		Properties = properties;
		Behaviors = behaviors;
	}

	public T GetComponent<T>() where T : Component
	{
		for (let c in Components)
		{
			if (c is T)
			{
				return (T)c;
			}
		}

		return default;
	}

	public T RequireComponent<T>(StringView word) where T : Component
	{
		let t = GetComponent<T>();
		if (t == null)
			Fail!(scope $"{Name} has no {typeof(T).GetName(.. scope .())} — {word} does not apply to it");
		return t;
	}

	public void ReplaceComponent(Component c)
	{
		Type newType = c.GetType();
		for (int i = Components.Count - 1; i >= 0; i--)
		{
			let existing = Components[i];
			if (existing.GetType().IsSubtypeOf(newType) || newType.IsSubtypeOf(existing.GetType()))
				Components.RemoveAt(i);
		}
		Components.Add(c);
	}

	public void AttachComponent(Component c)
	{
		for (let i in 0..<Components.Count)
		{
			var existing = Components[i];

			if (existing.GetType() == c.GetType())
			{
				delete existing;
				Components[i] = c;
				return;
			}
		}

		Components.Add(c);
	}

	public T GetProperty<T>() where T: Property
	{
		for (let p in Properties)
		{
			if (p.GetType() == typeof(T))
			{
				return (T)p;
			}
		}

		return default;
	}

	/*public T? RequireProperty<T>(StringView word) where T : Property?
	{
		let t = GetProperty<T>();
		if (t == null)
			Fail!(scope $"{Name} has no {typeof(T).GetName(.. scope .())} property — {word} does not apply to it");
		return t;
	}*/

	public void AttachProperty(Property p)
	{
		for (let i in 0..<Properties.Count)
		{
			var existing = Properties[i];

			if (existing.GetType() == p.GetType())
			{
				delete existing;
				Properties[i] = p;
				return;
			}
		}

		Properties.Add(p);
	}

	public T GetBehavior<T>() where T : Behavior
	{
		for (let b in Behaviors)
		{
			if (b is T)
			{
				return (T)b;
			}
		}

		return default;
	}

	public T RequireBehavior<T>(StringView word) where T : Behavior
	{
		let t = GetBehavior<T>();
		if (t == null)
			Fail!(scope $"{Name} has no {typeof(T).GetName(.. scope .())} behavior — {word} does not apply to it");
		return t;
	}

	public void AttachBehavior(Behavior b)
	{
		for (let existing in Behaviors)
		{
			if (existing.GetType() == b.GetType())
				Fail!(scope $"{Name} already has a {b.GetType().GetName(.. scope .())} behavior");
		}
		Behaviors.Add(b);
	}

	public static bool operator ==(Widget lhs, Widget rhs)
	{
		if (lhs.Name != rhs.Name)
		{
			return false;
		}

		if (lhs.Components.Count != rhs.Components.Count)
		{
			return false;
		}

		if (lhs.Properties.Count != rhs.Properties.Count)
		{
			return false;
		}

		if (lhs.Behaviors.Count != rhs.Behaviors.Count)
		{
			return false;
		}

		for (let i in 0..<lhs.Components.Count)
		{
			let lhsComp = lhs.Components[i];
			let rhsComp = rhs.Components[i];

			if (lhsComp.GetType() != rhsComp.GetType())
			{
				return false;
			}

			if (lhsComp.Describe(..scope .()) != rhsComp.Describe(..scope .()))
			{
				return false;
			}
		}

		for (let i in 0..<lhs.Properties.Count)
		{
			let lhsProp = lhs.Properties[i];
			let rhsProp = rhs.Properties[i];

			if (lhsProp.GetType() != rhsProp.GetType())
			{
				return false;
			}

			if (lhsProp.Describe(..scope .()) != rhsProp.Describe(..scope .()))
			{
				return false;
			}
		}

		for (let i in 0..<lhs.Behaviors.Count)
		{
			let lhsBeh = lhs.Behaviors[i];
			let rhsBeh = rhs.Behaviors[i];

			if (lhsBeh.GetType() != rhsBeh.GetType())
			{
				return false;
			}

			if (lhsBeh.Describe(..scope .()) != rhsBeh.Describe(..scope .()))
			{
				return false;
			}
		}

		return true;
	}

	public static bool operator !=(Widget lhs, Widget rhs) => !(lhs == rhs);
}