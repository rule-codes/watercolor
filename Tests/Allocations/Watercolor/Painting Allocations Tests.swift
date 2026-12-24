#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Picture
    import Testing
    import Threefry
    import Watercolor

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let key = Threefry.Key(seed: 1)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let origin = Picture.Plane.Point<2>.zero
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let page = Watercolor.Paper(width: 1.5, height: 1.5, medium: Watercolor.Medium(paper: .black, ink: .black, glow: [.black]))
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let glint = Watercolor.Glint(at: origin, strength: 1.5, radius: 1.5, tint: .black)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let glow = Watercolor.Glow(at: origin, radius: 1.5, strength: 1.5)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let shadow = Watercolor.Shadow(under: origin, rx: 1.5, tint: .black)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let path = Watercolor.Path([origin], near: 1.5, far: 1.5, .black, 1.5)
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let wet = Watercolor.Wet([Watercolor.Wet.Drop(origin, rx: 1.5, ry: 1.5, start: 1, span: 1)], seed: key, clock: 1)

        @Test
        func `an aside allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Watercolor.Aside(Self.glint)
            Self.record("Watercolor.Aside.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `an entered painting allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Watercolor.Entered(Self.glint, entry: Watercolor.Pen.Entry())
            Self.record("Watercolor.Entered.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a faded painting allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Watercolor.Faded(Self.glint, shown: 1.5)
            Self.record("Watercolor.Faded.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a glint allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Self.glint
            Self.record("Watercolor.Glint.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a glow allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Self.glow
            Self.record("Watercolor.Glow.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a path allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Self.path
            Self.record("Watercolor.Path.paint(on:)", expected: 10) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a shadow allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Self.shadow
            Self.record("Watercolor.Shadow.paint(on:)", expected: 42) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a placed painting allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Watercolor.Placed(Self.glint, by: Picture.Transform(at: Self.origin))
            Self.record("Watercolor.Placed.paint(on:)", expected: 10) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a soaked painting allocates the elements it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.key, paper: Self.page)
            let painting = Watercolor.Soaked(Self.glint, wet: Self.wet)
            Self.record("Watercolor.Soaked.paint(on:)", expected: 6) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a group of one hashable painting holds its parts, its key and its marks`() {
            Self.record("Watercolor.Group.init(_: Painting)", expected: 3) {
                Benchmark.consume(Watercolor.Group(Self.glint))
            }
        }

        @Test
        func `a group of one painting holds its parts, its key and its marks`() {
            Self.record("Watercolor.Group.init(_: some Watercolor.Painting)", expected: 2) {
                Benchmark.consume(Watercolor.Group(Watercolor.Strokes({ _ in })))
            }
        }

        @Test
        func `a built hashable expression holds what its group holds`() {
            Self.record("Watercolor.Group.Builder.buildExpression(_: Painting)", expected: 3) {
                Benchmark.consume(Watercolor.Group.Builder.buildExpression(Self.glint))
            }
        }

        @Test
        func `a built expression holds what its group holds`() {
            Self.record("Watercolor.Group.Builder.buildExpression(_: some Watercolor.Painting)", expected: 2) {
                Benchmark.consume(Watercolor.Group.Builder.buildExpression(Watercolor.Strokes({ _ in })))
            }
        }

        @Test
        func `a node of a hashable painting holds its key and its marks`() {
            Self.record("Watercolor.Node.init(_: Painting)", expected: 2) {
                Benchmark.consume(Watercolor.Node(Self.glint))
            }
        }

        @Test
        func `a node of a painting holds its marks`() {
            Self.record("Watercolor.Node.init(_: some Watercolor.Painting)", expected: 1) {
                Benchmark.consume(Watercolor.Node(Watercolor.Strokes({ _ in })))
            }
        }

        @Test
        func `a painted key holds the boxed painting`() {
            Self.record("Watercolor.Nodes.Painted.init(_:)", expected: 1) {
                Benchmark.consume(Watercolor.Nodes.Painted(Self.glint))
            }
        }
    }
#endif
