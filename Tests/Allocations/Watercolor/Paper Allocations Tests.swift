#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Picture
    import Testing
    import Threefry
    import Watercolor

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let paper = Watercolor.Paper(
            width: 1080,
            height: 1350,
            medium: Watercolor.Medium(paper: .white, ink: .black, glow: [])
        )
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let top = 600.0
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let seed = Threefry.Key(seed: 3)

        @Test
        func `a sheet of paper allocates only what its elements hold`() {
            Self.record("Watercolor.Paper.sheet()", expected: 27) { Benchmark.consume(Self.paper.sheet()) }
        }

        @Test
        func `a band of paper allocates what its element holds and the working memory of its rough edge`() {
            Self.record("Watercolor.Paper.band(top:seed:)", expected: 41) {
                Benchmark.consume(Self.paper.band(top: Self.top, seed: Self.seed))
            }
        }

        @Test
        func `a sheet without nodes given makes its own`() {
            Self.record("Watercolor.Sheet.init(seed:paper:nodes:)", expected: 1) {
                Benchmark.consume(Watercolor.Sheet(seed: Self.seed, paper: Self.paper))
            }
        }
    }
#endif
