using System;
using System.Collections;

namespace WordUI;

public sealed class Widget
{
	public StringView Name;
	public Rect Bounds;

	public List<Component> Components { get; private set; }
	public List<Property> Properties { get; private set; }
	public List<Behavior> Behaviors { get; private set; }

	public this(String name, List<Component> components, List<Property> properties, List<Behavior> behaviors)
	{
		Name = name;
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
		for (let existing in Components)
		{
			if (existing.GetType() == c.GetType())
				Fail!(scope $"{Name} already has a {c.GetType().GetName(.. scope .())} component");
		}
		Components.Add(c);
	}

	public T GetProperty<T>() where T : Property
	{
		for (let p in Properties)
		{
			if (p is T)
			{
				return (T)p;
			}
		}

		return default;
	}

	public T RequireProperty<T>(StringView word) where T : Property
	{
		let t = GetProperty<T>();
		if (t == null)
			Fail!(scope $"{Name} has no {typeof(T).GetName(.. scope .())} property — {word} does not apply to it");
		return t;
	}

	public void AttachProperty(Property p)
	{
		for (let existing in Properties)
		{
			if (existing.GetType() == p.GetType())
			{
				Properties.Remove(existing);
				/*Fail!(scope $"{Name} already has a {p.GetType().GetName(.. scope .())} property");*/
			}
		}

		Properties.Add(p);
	}

	public T GetBehavior<T>() where T : Behavior
	{
		for (let b in Behaviors)
		{
			let t = b as T;
			if (t != null)
				return t;
		}
		return null;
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
}