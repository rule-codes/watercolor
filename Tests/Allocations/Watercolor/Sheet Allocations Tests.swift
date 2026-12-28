#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Picture
    import Testing
    import Threefry
    import Watercolor

    extension Allocations {
        static let seeded = Threefry.Key(seed: 1)
        static let corner = Picture.Plane.Point<2>.zero
        static let card = Watercolor.Paper(width: 1.5, height: 1.5, medium: Watercolor.Medium(paper: .black, ink: .black, glow: [.black]))
        static let spark = Watercolor.Glint(at: corner, strength: 1.5, radius: 1.5, tint: .black)
        static let oval = Watercolor.Vignette(center: corner, rx: 1.5, ry: 1.5, seed: seeded)
        static let water = Watercolor.Wet([Watercolor.Wet.Drop(corner, rx: 1.5, ry: 1.5, start: 1, span: 1)], seed: seeded, clock: 1)

        @Test
        func `a band allocates the outline its wash keeps`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.band(_:width:_:_:on:taper:)", expected: 2) {
                Benchmark.consume(sheet.band([Self.corner], width: 1.5, .black, 1.5))
            }
        }

        @Test
        func `a dot allocates its stroke, its kept pieces and its element`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.dot(_:_:alpha:)", expected: 18) {
                Benchmark.consume(sheet.dot(Self.corner, 1.5))
            }
        }

        @Test
        func `a glow allocates the falloff it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.glow(_:radius:strength:)", expected: 8) {
                Benchmark.consume(sheet.glow(Self.corner, radius: 1.5))
            }
        }

        @Test
        func `one hatch line allocates its stroke, its path and its pieces`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.hatch(_:_:count:spread:length:angle:width:)", expected: 36) {
                Benchmark.consume(sheet.hatch(Self.corner, Self.corner, count: 1, spread: .zero, length: 1.5, angle: 1.5))
            }
        }

        @Test
        func `a lift allocates the falloff it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.lift(_:radius:strength:core:)", expected: 8) {
                Benchmark.consume(sheet.lift(Self.corner, radius: 1.5, strength: 1.5))
            }
        }

        @Test
        func `a light allocates the falloff it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.light(_:_:radius:core:)", expected: 8) {
                Benchmark.consume(sheet.light(Self.corner, .black, radius: 1.5, core: 1.5))
            }
        }

        @Test
        func `a shine allocates the falloff it leaves on the sheet`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.shine(_:_:radius:core:)", expected: 8) {
                Benchmark.consume(sheet.shine(Self.corner, .black, radius: 1.5, core: 1.5))
            }
        }

        @Test
        func `a line of one point allocates its stroke and its kept path`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.line(_:width:closure:sampling:gaps:weight:alpha:)", expected: 4) {
                Benchmark.consume(sheet.line([Self.corner]))
            }
        }

        @Test
        func `a wash of one point allocates what its node keeps`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.wash(_:_:_:on:offset:rag:pool:blur:sampling:blots:granulate:)", expected: 4) {
                Benchmark.consume(sheet.wash([Self.corner], .black, 1.5))
            }
        }

        @Test
        func `a part of one point allocates its wash and its line`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.part(_:_:_:size:pen:under:sampling:)", expected: 7) {
                Benchmark.consume(sheet.part([Self.corner], .black, 1.5, size: 1.5, pen: 1.5))
            }
        }

        @Test
        func `painting a sheet allocates the elements the painting leaves`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.paint(_: some Watercolor.Painting)", expected: 8) {
                Benchmark.consume(sheet.paint(Self.spark))
            }
        }

        @Test
        func `painting an inner painting allocates its key and the elements taken`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.paint(inner:)", expected: 6) {
                Benchmark.consume(sheet.paint(inner: Self.spark))
            }
        }

        @Test
        func `a reused painting allocates its key and the elements taken`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.reuse(_:)", expected: 5) {
                Benchmark.consume(sheet.reuse(Self.spark))
            }
        }

        @Test
        func `a vignette mask allocates its shape and the working memory of its rough edge`() {
            Self.record("Watercolor.Vignette.mask(grow:soft:inset:)", expected: 23) {
                Benchmark.consume(Self.oval.mask())
            }
        }

        @Test
        func `a vignette boundary allocates its masks and their working memory`() {
            Self.record("Watercolor.Vignette.boundary(grow:soft:)", expected: 79) {
                Benchmark.consume(Self.oval.boundary())
            }
        }

        @Test
        func `a wet front allocates the reveal's element`() {
            Self.record("Watercolor.Wet.front()", expected: 4) {
                Benchmark.consume(Self.water.front())
            }
        }

        @Test
        func `a wet mask allocates the reveal's element`() {
            Self.record("Watercolor.Wet.mask(_:)", expected: 3) {
                Benchmark.consume(Self.water.mask())
            }
        }

        @Test
        func `a reveal holds the seeds of its drops`() {
            Self.record("Watercolor.Wet.reveal", expected: 1) {
                Benchmark.consume(Self.water.reveal)
            }
        }

        @Test
        func `a picture of a sheet allocates its layers`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Picture.init(_:vignette:ink:placed:over:paper:)", expected: 21) {
                Benchmark.consume(Picture(sheet, vignette: Self.oval))
            }
        }

        struct Still: Watercolor.Question {
            var holds: Bool { true }
        }

        struct Single: Watercolor.Composition {
            var body: some Watercolor.Painting { Allocations.spark }
        }

        struct Noting: Watercolor.Painting, Hashable {
            func paint(on sheet: inout Watercolor.Sheet) {
                guard let trace = sheet.asking else { return }
                Allocations.record("Watercolor.Trace.note(_:)", expected: 1) { Benchmark.consume(trace.note(Still())) }
            }
        }

        @Test
        func `a composition allocates the elements its body leaves`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            let painting = Single()
            Self.record("Watercolor.Composition.paint(on:)", expected: 8) {
                Benchmark.consume(painting.paint(on: &sheet))
            }
        }

        @Test
        func `a node allocates the elements its painting leaves`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            let node = Watercolor.Node(Self.spark)
            Self.record("Watercolor.Node.paint(on:)", expected: 4) {
                Benchmark.consume(node.paint(on: &sheet))
            }
        }

        @Test
        func `asking a sheet that keeps no trace allocates nothing`() {
            let sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            Self.record("Watercolor.Sheet.ask(_:)", expected: 0) {
                Benchmark.consume(sheet.ask(Still()))
            }
        }

        @Test
        func `noting a question keeps it`() {
            var sheet = Watercolor.Sheet(seed: Self.seeded, paper: Self.card)
            sheet.reuse(Noting())
        }
    }
#endif
