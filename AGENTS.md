# AGENTS.md

Guidance for AI agents (and humans) working on the WordUI codebase.

## Overview

WordUI is a stack-based (concatenative) UI framework for the Beef programming language.
UIs are built from a shared UI stack and small, composable words (Forth/Factor style).
The two driving goals are composability and factoring: any piece of UI should be
extractable into a new word and reused.

## Repository layout

- `WordUI/` — core framework (no rendering). Widget/Property/Component model, the
  `OpStack`/`BuildStack` record+build stacks, the `WordUI` static builder, `LayoutEngine`,
  the `App` base class (pointer-event dispatch), the `ICanvas` interface, and diagnostics.
- `WordUI.Dictionary/` — the vocabulary: properties, components, widgets, events, and
  words. This is where new words are added. (BeefLib; `DefaultNamespace = "WordUI"`.)
- `WordUI.Raylib/` — Raylib backend (`RaylibCanvas`). The working backend used for
  dogfooding. `RaylibBackend.bf` is commented out / stale.
- `WordUI.SDL/` — SDL3 backend (`SDLCanvas`). Secondary; advanced primitives
  (ellipse/polygon/arc/gradient) fall back to rectangles.
- `libs/raylib-beef/` — vendored Raylib bindings (git submodule).
- `assets/fonts/` — Funnel Sans / Funnel Display TTFs.

Key files:

- `WordUI/src/Widget.bf` — the `Widget` type (two bags: properties + components).
- `WordUI/src/Component.bf` — component interfaces plus `ChildrenComponent`.
- `WordUI/src/WordUI.bf` — the static builder, record/build passes, container open/close.
- `WordUI/src/LayoutEngine.bf` — the measure + arrange passes.
- `WordUI/src/App.bf` — `App` base class (abstract `Run`/`UI`/`Resize`/`GetPointerInput`;
  `UpdateUI` runs input -> data writes before the app's scene draw; `RenderUI` runs
  record/build/layout/draw on top; `RunUI` calls both in sequence).
- `WordUI/src/EventFlags.bf` — the `EventFlags` enum (`Focused`/`Hovered`/`Pressed`/`Dragged`/`Clicked`).
- `WordUI/src/PointerInput.bf` — pointer state (`X`/`Y`/`IsDown`).
- `WordUI/src/ICanvas.bf` — the canvas interface (plus `Paint`, `Stroke`, `TextStyle`, `Point2`).
- `WordUI.Dictionary/src/Events/Events.bf` — `On` and the `Hovered`/`Focused`/`Pressed`/`Clicked`/`Dragged` words.
- `WordUI.Dictionary/src/Components/StackLayout.bf` — flex-like layout.
- `WordUI.Dictionary/src/Components/AbsoluteLayout.bf` — absolute layout.
- `WordUI.Dictionary/src/Components/SliderComponent.bf` — an `UpdateableComponent` (slider).
- `WordUI.Dictionary/src/Properties/` — `Sizing`, `Width`/`Height`, `Spacing`, `Padding`, etc.

## Core model

A `Widget` (`WordUI/src/Widget.bf`) has two lists:

- **Properties** — data (`Property` interface).
- **Components** — drawing, layout, and per-frame update logic (`Component` interface;
  sub-interfaces `DrawableComponent`, `MeasurableComponent`, `LayoutComponent`,
  `UpdateableComponent`).

Interaction is not a third bag. Each frame `App` hit-tests the pointer, records a
per-widget `EventFlags` mask, and dispatches it to the `On` word and to
`UpdateableComponent`s (see *Events / interaction* below). The old `Behavior` interface
and `Widget.Behaviors` list were removed.

**Invariant:** components never own their data. A component reads properties from its
owner widget via `GetProperty<T>()` / `RequireProperty<T>()` and falls back to a default
when the property is absent. Do not add data fields to a component that belong in a
property.

Component interfaces (`WordUI/src/Component.bf`):

- `DrawableComponent` — `DrawBackground` / `DrawContent` / `DrawForeground`.
- `MeasurableComponent` — `Dimension Measure(Widget owner, Dimension constraints)`.
- `LayoutComponent : MeasurableComponent` — adds `Arrange(Widget owner, Rect bounds)`.
- `UpdateableComponent` — `Update(Widget owner)`; called every frame by
  `App.UpdateWidgets` (which walks the widget tree) during the `UpdateUI` phase, i.e.
  BEFORE record/layout, so writes it makes are visible the same frame.
- `ChildrenComponent` — a component holding `List<Widget> Items`; how a container stores
  its kids.

## The stack-based builder (`WordUI/src/WordUI.bf`)

- Words are `static` methods in `extension WordUI` (see `WordUI.Dictionary/src/Widgets/`,
  `.../Properties/`, `.../Components/`, `.../Events/`).
- **Record pass:** `UI()` runs each frame and emits `Op` values (`Value`/`Widget`/
  `Property`/`Component`/`Open`/`Close`) into the current `OpStack`. `BeginRecord`/
  `EndRecord` rotate between two buffered stacks so the previous frame's ops can be diffed
  by `App.IsNewUI`.
- **Build pass:** when the recorded ops change, `WordUI.Build(opStack)` replays the
  `OpStack` into a `Widget` tree via the `BuildStack` (`BuildItem`: `Widget`/`Mark`/
  `Value`). `CreateWidget(name, id)` pushes a widget; `Attach(...)` attaches a
  component/property to the top widget.
- `WidgetIDTracker` assigns stable path-based `uint64` ids to widgets, so per-widget state
  (such as the current `EventFlags`) survives across frames.

### Container pattern (see `Stack.bf`, `Absolute.bf`)

```beef
public static void _HStack() => Push(.Open("HStack", true));
public static void HStack_()
{
    Push(.Widget("HStack"));
    Value(Orientation.Horizontal);
    Push(.Property(=> OrientationProperty.Ctor));
    Push(.Component("Stack", => StackLayout.Ctor));
    Push(.Close("HStack", true));
}
public static void HStack(delegate void() body) { _HStack(); body(); HStack_(); }
```

- `_X()` pushes `.Open(name, true)`, which opens a scope in `WidgetIDTracker` and a `Mark`
  on the `BuildStack`.
- `body()` places child widgets (they accumulate on the stack between the mark and the
  container).
- `X_()` pushes the container widget, attaches its layout component and defaults, then
  pushes `.Close(name, true)`. During `Build`, the close pops the container, collects the
  children between the `Mark` and the top, attaches them as a `ChildrenComponent`, and
  re-pushes the container.

### Postfix configuration (important)

Property words act on the most recently pushed widget (the top of the `BuildStack`). A
container body only places children; configure the container with property words written
**after** the container word.

```beef
HStack(scope () => { Label("A"); Label("B"); });
Spacing(8);   // applies to the HStack (now on top)
```

## Events / interaction

Pointer state is a `PointerInput` (`X`, `Y`, `IsDown`), supplied each frame by the app via
`App.GetPointerInput()` (the Raylib backend translates mouse input into one).

Each frame `App.UpdateUI` calls `ComputeEvents()`, which:

1. hit-tests the pointer against the widget tree (`MarkHoveredWidget`) — sets `.Hovered`
   on the whole ancestor chain and records the topmost hovered widget, then
2. derives `.Pressed` / `.Focused` / `.Clicked` / `.Dragged` transitions from the current
   and previous pointer state (`SetPressedClickedDragged`). A drag is flagged only once
   the pointer has moved past `dragSlop` (default 10px) while held down.

The result is a per-widget `EventFlags` mask (`None`/`Focused`/`Hovered`/`Pressed`/
`Dragged`/`Clicked`) queryable via `App.IsActive(id, flag)`.

### The `On` word (`WordUI.Dictionary/src/Events/Events.bf`)

Event words act on `CurrentWidgetId` — the widget most recently pushed at record time. The
handler body runs only while the event is active for that widget:

```beef
Button("Save");
Clicked(scope () => {
    // runs on the frame the button is clicked
});
```

- `On(EventFlags, handler)` is the general form; `Hovered`, `Focused`, `Pressed`,
  `Clicked`, and `Dragged` are shorthands for it.
- `On` wraps the handler in a `.Open(name, false)` scope (so widgets pushed inside the
  body get distinct ids) and restores `CurrentWidgetId` afterwards.

### Per-frame components

Components that need to write bound data from input every frame implement
`UpdateableComponent` and check `App.Instance.IsActive(owner.Id, flag)`. Their `Update`
runs in the `UpdateUI` phase — before the record pass and before the app's own scene draw
— so the value they write is fresh for both. `SliderComponent`
(`WordUI.Dictionary/src/Components/SliderComponent.bf`) is the reference example: while
`.Pressed`, it reads `MutableProperty` (a `Ptr` to a `float`), plus `MinProperty`,
`MaxProperty`, and `StepProperty`, and writes the snapped value back through the pointer.

## Layout engine (`WordUI/src/LayoutEngine.bf`)

Two passes:

1. `MeasureWidget` — compute preferred `Dimension`. A widget with a `LayoutComponent`
   delegates to `layout.Measure`; otherwise it takes the max of its measurable components.
2. `ArrangeWidget` — assign `Bounds` then position children. `ArrangeWidget` sets
   `widget.Bounds = bounds` first, then calls `layout.Arrange`, then recurses into `Children`.

**Root sizing:** the root's bounds equal the `available` rect passed to `LayoutEngine.Run`
(`App.RenderUI` passes a `(0, 0, Dimensions.Width, Dimensions.Height)` rect). Containers must
NOT hardcode app-size `Sizing` — the root fills automatically, and a hardcoded size breaks
nesting (a parent reads a child's `Sizing` and applies it).

### Sizing (`WordUI.Dictionary/src/Properties/SizingProperty.bf`)

The `Sizing` enum is `Unconstrained` / `Fixed(v)` / `Min(v)` / `Max(v)` / `Percent(v)` /
`Range(min, max)`, with `.Apply(intrinsic, parentConstraint)`. Per axis via
`WidthProperty` / `HeightProperty` and the words `Width(Sizing)`, `Height(Sizing)`, and
`Size(width?, height?)`, which sets only the axes you pass. `Width`/`Height`/`Size`
overwrite the matching axis property, so the later word wins on that axis.
`FixedSizeProperty` was removed.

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

- **Measure/draw must agree in canvases:** text `MeasureText` spacing must equal
  `DrawText` spacing, or labels overlap. (Recently fixed in `RaylibCanvas`.)
- **`FontProperty` is not wired into canvases** — `Font(12)` has no effect; the canvas
  uses its own font size. Font-size words are currently inert.
- **Dependency direction:** core `WordUI` must not reference `WordUI.Dictionary` types
  (Dictionary depends on WordUI). Shared layout helpers that use `Width`/`Height` belong
  in the Dictionary project, not core.
- **Container close preserves declaration order**: `WordUI.Build` pops children LIFO and
  uses `AddFront` to re-establish declaration order. Do not remove that — `StackLayout`
  relies on child order.
- **`WordUI.Dictionary` declares `StartupObject = "WordUI.Dictionary.Program"` but there
  is no `Program.bf`** — no runnable demo is committed.
- **SDL backend is secondary** (`SDLCanvas`); advanced primitives are TODO fallbacks.
  `RaylibBackend.bf` is commented out.
- The color struct is `Couleur` and the word is `Colour`.
- **Attach `SliderComponent` to a fixed-size track, never a widget whose bounds depend
  on the bound value** (e.g. a label showing the value). The slider maps `pointer.X` using
  `owner.Bounds`; if those bounds change with the value, value → text → bounds → value forms
  a feedback loop that oscillates between a few snapped values even when the pointer is still.

## Status / roadmap

Done: widget model, stack builder, layout engine, `StackLayout`/`AbsoluteLayout`, the
starter vocabulary (`Label`, `Button`, `Absolute`, `HStack`/`VStack`), pointer events
(hover/focus/press/click/drag via `EventFlags` + the `On` word), `UpdateableComponent`
(with `SliderComponent`), and the Raylib canvas.

Known gaps: per-widget font size, SDL3 backend update, a committed demo/test app, and
polish items such as `Stretch` versus explicit cross-size handling. Click/drag handling is
newly added and not yet fully verified.

## Working notes

- This repo is edited in the Beef IDE, which may hold OS file locks on open files; writes
  can fail with a sharing violation and need a retry (or closing the tab).
- The agent environment may not have the Beef compiler; make changes conservatively and
  verify by building in the Beef IDE.
