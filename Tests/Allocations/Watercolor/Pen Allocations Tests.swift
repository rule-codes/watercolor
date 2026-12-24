#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Watercolor

    extension Allocations {
        @Test
        func `drawing a stroke advances the pen without allocating`() {
            var pen = Watercolor.Pen()
            Self.record("Watercolor.Pen.drawn(_:)", expected: 0) {
                Benchmark.consume(pen.drawn(100))
            }
        }
    }
#endif
