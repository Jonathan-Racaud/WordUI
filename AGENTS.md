# AGENTS.md

Guidance for AI agents (and humans) working on the WordUI codebase.

## Overview

WordUI is a stack-based (concatenative) UI framework for the Beef programming language.
UIs are built from a shared UI stack and small, composable words (Forth/Factor style).
The two driving goals are composability and factoring: any piece of UI should be
extractable into a new word and reused.

## Repository layout

- `WordUI/` — core framework (no rendering). Widget/Property/Behavior/Component model,
  the `UIStack`/`UIStackItem` data stack, the `WordUI` static builder, `LayoutEngine`,
  the `App` base class, the `IPainter` interface, and diagnostics.
- `WordUI.Dictionary/` — the vocabulary: properties, components, widgets, and words. This
  is where new words are added. (BeefLib; `DefaultNamespace = "WordUI"`.)
- `WordUI.Raylib/` — Raylib backend (`RaylibPainter`). The working backend used for
  dogfooding. `RaylibBackend.bf` is commented out / stale.
- `WordUI.SDL/` — SDL3 backend. Out of date (uses `Size`/`Color` instead of
  `Dimension`/`Couleur`).
- `libs/raylib-beef/` — vendored Raylib bindings (git submodule).
- `assets/fonts/` — Funnel Sans / Funnel Display TTFs.

Key files:

- `WordUI/src/Widget.bf` — the `Widget` type (three bags).
- `WordUI/src/Component.bf` — component interfaces plus `Children`.
- `WordUI/src/WordUI.bf` — the static builder and container open/close.
- `WordUI/src/LayoutEngine.bf` — the measure + arrange passes.
- `WordUI/src/App.bf` — `App` base class (`BuildUI`/`LayoutUI`/`RenderUI`).
- `WordUI/src/IPainter.bf` — the painter interface.
- `WordUI.Dictionary/src/Components/StackLayout.bf` — flex-like layout.
- `WordUI.Dictionary/src/Components/AbsoluteLayout.bf` — absolute layout.
- `WordUI.Dictionary/src/Properties/` — `Sizing`, `Width`/`Height`, `Spacing`, `Padding`, etc.

## Core model

A `Widget` (`WordUI/src/Widget.bf`) has three lists:

- **Properties** — data (`Property` interface).
- **Components** — drawing and/or layout (`Component` interface; sub-interfaces
  `DrawableComponent`, `MeasurableComponent`, `LayoutComponent`).
- **Behaviors** — interaction (`Behavior` abstract class).

**Invariant:** components never own their data. A component reads properties from its
owner widget via `GetProperty<T>()` / `RequireProperty<T>()` and falls back to a default
when the property is absent. Do not add data fields to a component that belong in a
property.

Component interfaces (`WordUI/src/Component.bf`):

- `DrawableComponent` — `DrawBackground` / `DrawContent` / `DrawForeground`.
- `MeasurableComponent` — `Dimension Measure(Widget owner, Dimension constraints)`.
- `LayoutComponent : MeasurableComponent` — adds `Arrange(Widget owner, Rect bounds)`.
- `Children` — a component holding `List<Widget> Items`; how a container stores its kids.

## The stack-based builder (`WordUI/src/WordUI.bf`)

- `WordUI` is a static class owning the UI stack (`UIStack` of `UIStackItem`:
  `Str`/`Int`/`Float`/`Bool`/`Widget`/`Mark`/`None`).
- Words are `static` methods in `extension WordUI` (see `WordUI.Dictionary/src/Widgets/`).
- `CreateWidget(name)` pushes a widget. `Attach(...)` attaches a component/property/behavior
  to `Top()`. `Push`/`Pop`/`Peek` manipulate the stack.

### Container pattern (see `Stack.bf`, `Absolute.bf`)

```beef
public static void _HStack() => OpenContainer(stackName);
public static void HStack_()
{
    CreateWidget(stackName);
    Attach(new:alloc StackLayout());
    Orientation(.Horizontal);
    CloseContainer(stackName);
}
public static void HStack(delegate void() body) { _HStack(); body(); HStack_(); }
```

- `_X()` pushes a `Mark`.
- `body()` places child widgets (they accumulate on the stack).
- `X_()` creates the container widget, attaches its layout and defaults, then
  `CloseContainer` pops the container, collects children between the marker and the top,
  attaches them as a `Children` component, and re-pushes the container.

### Postfix configuration (important)

Property words act on `Top()` — the most recently pushed widget. A container body only
places children; configure the container with property words written **after** the
container word.

```beef
HStack(scope () => { Label("A"); Label("B"); });
Spacing(8);   // applies to the HStack (now on top)
```

## Layout engine (`WordUI/src/LayoutEngine.bf`)

Two passes:

1. `MeasureWidget` — compute preferred `Dimension`. A widget with a `LayoutComponent`
   delegates to `layout.Measure`; otherwise it takes the max of its measurable components.
2. `ArrangeWidget` — assign `Bounds` then position children. `ArrangeWidget` sets
   `widget.Bounds = bounds` first, then calls `layout.Arrange`, then recurses into `Children`.

**Root sizing:** the root's bounds equal the `available` rect passed to `LayoutEngine.Run`
(`App.LayoutUI` passes `App.Dimensions`). Containers must NOT hardcode app-size `Sizing` —
the root fills automatically, and a hardcoded size breaks nesting (a parent reads a
child's `Sizing` and applies it).

### Sizing (`WordUI.Dictionary/src/Properties/SizingProperty.bf`)

The `Sizing` enum is `Unconstrained` / `Fixed(v)` / `Min(v)` / `Max(v)` / `Percent(v)` /
`Range(min, max)`, with `.Apply(intrinsic, parentConstraint)`. Per axis via
`WidthProperty` / `HeightProperty` and the words `Width(Sizing)`, `Height(Sizing)`, and
`Sizing(width, height)`. `Sizing(w)` sets both axes (height defaults to `Unconstrained`),
overwriting any prior `Width`/`Height` — do not mix `Sizing(...)` with separate
`Width`/`Height` on the same widget. `FixedSizeProperty` was removed.

`StackLayout` (`HStack`/`VStack`) reads `Orientation` (main axis), `Spacing`, `Padding`,
`Alignment` (`Start`/`Center`/`End`/`Stretch`), and per-child `Width`/`Height`.
`MeasureChild` measures a child via `LayoutEngine.MeasureWidget` then applies its
`Width`/`Height` per axis. `Percent` is relative to the parent's content box.

`AbsoluteLayout`: each child has a `Position` (`PositionProperty`) and a size from
`Width`/`Height`. The container sizes to its children (max of `position + size`).

## Conventions

- Beef source; one type per `.bf` file, named after the type.
- Tabs for indentation. `let` for inferred locals. Explicit `if (x == null)` checks (the
  codebase avoids `?.` / `??`).
- Target-typed struct literals use `.(...)`.
- Words live in `extension WordUI` in `namespace WordUI`. Most dictionary types are in
  `namespace WordUI`; `AbsoluteLayout` is in `namespace WordUI.Components` (inconsistent).
- `GetProperty<T>()` returns `default` (null for classes) — check for null. Use
  `RequireProperty<T>(word)` only when absence is a hard error.

## Gotchas

- **Measure/draw must agree in painters:** text `MeasureText` spacing must equal
  `DrawText` spacing, or labels overlap. (Recently fixed in `RaylibPainter`.)
- **`FontProperty` is not wired into painters** — `Font(12)` has no effect; the painter
  uses its own font size. Font-size words are currently inert.
- **Dependency direction:** core `WordUI` must not reference `WordUI.Dictionary` types
  (Dictionary depends on WordUI). Shared layout helpers that use `Width`/`Height` belong
  in the Dictionary project, not core.
- **`CloseContainer` preserves declaration order** by reversing after popping (LIFO pops
  in reverse). Do not remove that reverse — `StackLayout` relies on child order.
- **`WordUI.Dictionary` declares `StartupObject = "WordUI.Dictionary.Program"` but there
  is no `Program.bf`** — no runnable demo is committed.
- **SDL backend is stale** (`SDLPainter` uses `Size`/`Color`; `IPainter` uses
  `Dimension`/`Couleur`). `RaylibBackend.bf` is commented out.
- The color struct is `Couleur` and the word is `Colour`.

## Status / roadmap

Done: widget model, stack builder, layout engine, `StackLayout`/`AbsoluteLayout`, the
starter vocabulary (`Label`, `Button`, `Absolute`, `HStack`/`VStack`), and the Raylib
painter.

Known gaps: per-widget font size, concrete `Behavior`s (click/hover/...), SDL3 backend
update, a committed demo/test app, and polish items such as `Stretch` versus explicit
cross-size handling.

## Working notes

- This repo is edited in the Beef IDE, which may hold OS file locks on open files; writes
  can fail with a sharing violation and need a retry (or closing the tab).
- The agent environment may not have the Beef compiler; make changes conservatively and
  verify by building in the Beef IDE.
