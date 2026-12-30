# watercolor

Use this package when a picture of picture should look painted in watercolour on cream paper: transparent washes that pool at their edges and granulate, loose ink lines broken in places and drawn on by a pen over time, lifted highlights, warm glows, cut-outs that keep a figure in front of what lies behind it, and washes that run in...

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/watercolor", branch: "main")`
- `.product(name: "Watercolor", package: "watercolor")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Watercolor` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Watercolor

- `Watercolor` (enum)
- `Watercolor.Aside` (struct)
- `Watercolor.Composition` (protocol)
- `Watercolor.Contour` (enum)
- `Watercolor.Contour.Sampling` (enum)
- `Watercolor.Entered` (struct)
- `Watercolor.Faded` (struct)
- `Watercolor.Glint` (struct)
- `Watercolor.Glow` (struct)
- `Watercolor.Group` (struct)
- `Watercolor.Group.Builder` (enum)
- `Watercolor.Medium` (struct)
- `Watercolor.Node` (struct)
- `Watercolor.Nodes` (class)
- `Watercolor.Nodes.Painted` (struct)
- `Watercolor.Painting` (protocol)
- `Watercolor.Paper` (struct)
- `Watercolor.Paper.Laying` (enum)
- `Watercolor.Path` (struct)
- `Watercolor.Pen` (struct)
- `Watercolor.Pen.Entry` (struct)
- `Watercolor.Placed` (struct)
- `Watercolor.Plane` (enum)
- `Watercolor.Question` (protocol)
- `Watercolor.Shadow` (struct)
- `Watercolor.Sheet` (struct)
- `Watercolor.Sheet.Taper` (enum)
- `Watercolor.Sheet.Under` (enum)
- `Watercolor.Sheet.Weight` (enum)
- `Watercolor.Soaked` (struct)
- `Watercolor.Stroke` (struct)
- `Watercolor.Stroke.Path` (struct)
- `Watercolor.Stroke.Piece` (struct)
- `Watercolor.Strokes` (struct)
- `Watercolor.Trace` (class)
- `Watercolor.Vignette` (struct)
- `Watercolor.Wash` (struct)
- `Watercolor.Wet` (struct)
- `Watercolor.Wet.Drop` (struct)
- `Watercolor.Wet.Tone` (enum)
- `Watercolor.Wet.Wash` (struct)
