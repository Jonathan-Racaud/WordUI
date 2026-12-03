# WordUI

A stack-based UI framework for the [Beef](https://www.beeflang.org/) programming language.

WordUI builds interfaces the way a concatenative language builds programs: a shared UI stack and small, composable **words** (in the Forth/Factor sense). You compose widgets by pushing them onto the stack and applying words that attach data, drawing, and behavior. Because every piece of UI is a word, layout and widgets are trivial to factor out and reuse.

## Status

**Early development / work in progress.** The core (widget model, stack-based builder, two-pass layout engine) and a starter vocabulary (`Label`, `Button`, `Absolute`, `HStack`/`VStack`) are implemented and working. Rendering goes through a painter interface; the Raylib backend is functional and used for dogfooding, while the SDL3 backend is out of date. There is no standalone demo app committed to this repo yet.

## A widget is three bags

```text
Widget = Properties (data) + Components (drawing/layout) + Behaviors (interaction)
```

- **Properties** — plain data (`Text`, `Color`, `Padding`, `Spacing`, `Sizing`, …).
- **Components** — drawing and layout (`TextComponent`, `BackgroundComponent`, `StackLayout`, `AbsoluteLayout`, …). A component never stores its own data; it reads properties from its owner widget and falls back to a default when a property is absent.
- **Behaviors** — interactions (click, hover, …). The model exists; no built-in behaviors yet.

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

## Projects

| Project | Role |
| --- | --- |
| `WordUI` | Core: widget model, stack builder, layout engine, painter interface |
| `WordUI.Dictionary` | The vocabulary: words, properties, components, widgets |
| `WordUI.Raylib` | Raylib rendering backend (working) |
| `WordUI.SDL` | SDL3 rendering backend (out of date) |

## Layout

Two-pass (measure, then arrange) via the `LayoutComponent` interface. `StackLayout` (`HStack`/`VStack`) provides flexbox-like layout: orientation, spacing, padding, cross-axis `Alignment` (`Start`/`Center`/`End`/`Stretch`), and per-axis child `Sizing` (`Unconstrained`/`Fixed`/`Min`/`Max`/`Percent`/`Range`). `AbsoluteLayout` places children at explicit `Position`s and sizes to its children.

## Building

Open `BeefSpace.toml` in the [Beef IDE](https://www.beeflang.org/). The projects build against the vendored [raylib-beef](libs/raylib-beef/raylib-beef) bindings (git submodule).

## License

No project license yet. (The vendored `libs/raylib-beef` carries its own license.)
