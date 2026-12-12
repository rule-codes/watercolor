#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Watercolor

    extension Allocations {
        @Test
        func `drawing a stroke advances the pen by a Rational gap`() {
            var pen = Watercolor.Pen()
            Self.record("Watercolor.Pen.drawn(_:)", expected: 12) {
                Benchmark.consume(pen.drawn(100))
            }
        }
    }
#endif
