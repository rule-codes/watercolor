public import Rational

extension Watercolor.Wet {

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
