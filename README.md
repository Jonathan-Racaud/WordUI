# WordUI

WordUI is an experimental immediate-mode UI framework for the Beef programing language inspired by the paradigm of concatenative languages such as FORTH or Factor.

```beef
VStack(scope [&]() => {
  Label("Title");

  HStack(scope [&]() => {
    Label("Angle:");

    Slider(Ptr(angle));
    Min(-100); Max(100); Step(5);

    Label(scope $"{angle}");
  });
});
```

Those languages operate on an implicit stack of value onto which you push and pop values and words.
Words are the functions of those languages and do not take any parameter as they act on the implicit stack.
WordUI follows is inspired by this paradigm and try to use it inside of an imperative language like Beef.
Unlike traditional and more modern UI framework you do not manipulate objects to define your UI, rather you manipulate an operation stack (`OpStack`) which defines the final UI and is internally used by the framework to build the final UI widget tree. 
This `OpStack` is also used to perform diffing and avoiding having to rebuild the tree every frame.

While it is inspired by languages like FORTH or Factor in its implementation and usage, the usage of the term "words" in WordUI is to refer to the UI functions that build define your UI.
They are allowed to, and the majority of them do, have parameters to help with using the framework.

Here are some of the features and goals of this experimental framework:

- PostFix API
- Composition of general purpose words to build your UI
- Factorization

The mental model to have when working with WordUI is that widgets are a composition of different `Property` and `Component` objects.
Where in most of UI framework you manipulate objects and their defined member properties, in WordUI you rather attach properties and components to a widget which is now a simple container for them.
`Property` are pure data and represent a UI concept (a minimum value, a color, some text, a state variable, etc).
`Component` are either responsible for how a widget will look like and/or how it will be laid-out.

Attaching a property or component to a widget is thus done through words that usually hide the lower level operations of pushing them onto the `OpStack`.
As an example, here is how the `Label` word is defined:

```beef
public static void Label(StringView value)
{
	Push(.Widget("Label"));
	Push(.Component("Text", => TextComponent.Ctor));
	Text(value);
	Width(.Unconstrained);
	Height(.Unconstrained);
	Colour(.Black);
}
```

`Text`, `Width`, `Height` and `Colour` are words that push a property onto the widget.
Here's how the `Width` property is defined:

```beef
[Property<Sizing>("Width")]
class WidthProperty {}

public static void Width(Sizing value)
{
	Value(value); // Helper method to push any T type onto the OpStack as a Variant.
	Push(.Property(=> WidthProperty.Ctor));
}
```

Pushing a property or component onto a widget is an attach or replace operation, meaning there can be only one property or component of a specific type for a given widget.
So to override a property means adding property attachment operation onto the `OpStack`.
For example, if we want to display the label in white instead of the default black we would do it like this:

```beef
Label("Some Text");
Colour(.White);
```

This also mean that you are not tied to the default implementation of a specific widget.
Let's say you want a Label to also act as a slider, in a traditional UI framework this could prove challenging and would require creating a new type that implement both behavior.
In WordUI it is as simple as attaching the `SliderComponent` onto the label so that it can now start acting like one:

```beef
Label("Some Text");
Push(=> SliderComponent.Ctor);
Mutable(Ptr(valueTheSliderShouldModify));
```

In the snippet above we simply push the SliderComponent onto the `OpStack` and use the `Mutable` word to push a `MutableProperty` that the `SliderComponent` will use when updating its state.
Because all operations are post fix and act on the parent widget, the `SliderComponent` and `MutableProperty` are attached to the `Label` widget.
Since most words keep the current widget on top of the `OpStack` we can also order those words as we want, but we do have to be careful they will target the correct one.
If instead we would have written the following code:

```beef
Push(=> SliderComponent.Ctor);
Mutable(Ptr(valueTheSliderShouldModify));
Label("Some Text");
```

Then we would either have an error because no widget is present to receive those properties and component or they would have been attached to the wrong widget (the one on top of the stack).

With those properties it is easy to factor part of our UI into reusable functions.
We could take the example above and define a `SliderLabel` word that we could now reuse whenever we need one:

```beef
VStack(scope () => {
  SliderLabel("Some Text", Ptr(valueToModify));
  
  SliderLabel("Some Text2", Ptr(valueToModify2));
  Min(10); Max(50);

  SliderLabel("Some Text3", Ptr(valueToModify3));
  Min(-200); Max(300); Step(5);
});

public static void SliderLabel(StringView text, Ptr value)
{
  Label(text);
  Push(=> SliderComponent.Ctor);
  Mutable(Ptr(valueTheSliderShouldModify));
}
```

As you can see we created our own `SliderLabel` word and we are still capable of influencing how the slider aspect of that newly created widget behave by overriding its min, max, and step properties.

Of course, you can also go lower level and implement your own Components and Property types to create UI elements and other containers that may not fit your needs. As long as you follow the same implementation philosophy and conventions, your own Property, Components and Words will look like they came from the framework itself.
