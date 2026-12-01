public import Rational

extension Watercolor.Wet {

    /// Where a painting runs in wet, before any clock: the drops that fall, the seed of their edges, and how much
    /// later than its neighbours it sinks back into the paper.
    public struct Wash: Sendable, Hashable {
        public var drops: [Watercolor.Wet.Drop]
        public var seed: UInt64
        public var sink: Rational

        public init(_ drops: [Watercolor.Wet.Drop], seed: UInt64 = 0, sink: Rational = .zero) {
            self.drops = drops
            self.seed = seed
            self.sink = sink
        }
    }
}
