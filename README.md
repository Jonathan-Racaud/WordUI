# WordUI

A stack-based UI framework for the [Beef](https://www.beeflang.org/) programming language.

WordUI builds interfaces the way a concatenative language builds programs: a shared UI stack and small, composable **words** (in the Forth/Factor sense). You compose widgets by pushing them onto the stack and applying words that attach data, drawing, and interaction. Because every piece of UI is a word, layout and widgets are trivial to factor out and reuse.

## Status

**Early development / work in progress.** The core (widget model, stack-based builder, two-pass layout engine) and a starter vocabulary (`Label`, `Button`, `Absolute`, `HStack`/`VStack`) are implemented and working, along with pointer events (hover, focus, press, click, drag) and per-frame update components. Rendering goes through a painter interface; the Raylib backend is functional and used for dogfooding, while the SDL3 backend is out of date. There is no standalone demo app committed to this repo yet.

## A widget is two bags

```text
Widget = Properties (data) + Components (drawing/layout/update)
```

- **Properties** — plain data (`Text`, `Colour`, `Padding`, `Spacing`, `Width`/`Height`, …).
- **Components** — drawing, layout, and per-frame update logic (`TextComponent`, `BackgroundComponent`, `StackLayout`, `AbsoluteLayout`, `SliderComponent`, …). A component never stores its own data; it reads properties from its owner widget and falls back to a default when a property is absent.
- **Interaction** — not a third bag. Pointer events (`Hovered`/`Focused`/`Pressed`/`Clicked`/`Dragged`) are computed each frame by `App` and dispatched through the `On` word; components that need per-frame logic implement `UpdateableComponent`. See [Events and interaction](#events-and-interaction).

## Example

```beef
using WordUI;

static void InfoLine(StringView label, StringView value)
{
    HStack(scope () => {
        Label(label);
        Label(value);
        Colour(.Blue);     // postfix: applies to the Label just pushed
    });
    Spacing(4);            // postfix: applies to the HStack
}

// inside an App subclass's UI():
VStack(scope () => {
    InfoLine("Word:",  word);
    InfoLine("Letter:", letter);
});
Padding(10);               // postfix: applies to the VStack
```

## Events and interaction

Each frame the app supplies pointer state (`PointerInput`: `X`, `Y`, `IsDown`) through
`App.GetPointerInput()`. `App` hit-tests the widget tree, then derives a per-widget
`EventFlags` mask — `Focused`, `Hovered`, `Pressed`, `Dragged`, `Clicked` — and exposes it
via `App.IsActive(id, flag)`.

Event words act on the most recently pushed widget and run their body only while that event
is active:

```beef
Button("Save");
Clicked(scope () => {
    // runs on the frame the button is clicked
});
```

- `On(EventFlags, handler)` is the general form; `Hovered`, `Focused`, `Pressed`,
  `Clicked`, and `Dragged` are shorthands.
- A drag is only reported once the pointer has moved past a small slop distance while held
  down.

Components that need to run each frame implement `UpdateableComponent` and check
`App.Instance.IsActive(owner.Id, flag)`. `SliderComponent` is the reference example: while
pressed, it reads a `RefProperty` (a `void*` to a `float`), `Min`/`Max`/`Step` properties,
and writes the snapped value back through the pointer.

## Projects

| Project | Role |
| --- | --- |
| `WordUI` | Core: widget model, stack builder, layout engine, event dispatch, painter interface |
| `WordUI.Dictionary` | The vocabulary: words, properties, components, widgets, events |
| `WordUI.Raylib` | Raylib rendering backend (working) |
| `WordUI.SDL` | SDL3 rendering backend (out of date) |

## Layout

Two-pass (measure, then arrange) via the `LayoutComponent` interface. `StackLayout` (`HStack`/`VStack`) provides flexbox-like layout: orientation, spacing, padding, cross-axis `Alignment` (`Start`/`Center`/`End`/`Stretch`), and per-axis child `Sizing` (`Unconstrained`/`Fixed`/`Min`/`Max`/`Percent`/`Range`). `AbsoluteLayout` places children at explicit `Position`s and sizes to its children.

## Building

Open `BeefSpace.toml` in the [Beef IDE](https://www.beeflang.org/). The projects build against the vendored [raylib-beef](libs/raylib-beef/raylib-beef) bindings (git submodule).

## License

No project license yet. (The vendored `libs/raylib-beef` carries its own license.)
