public import Rational

extension Watercolor.Pen {

    /// How the pen takes up a painting: when it starts on it, in seconds, the pause it leaves between lines and
    /// its speed. What is left `nil` stays as the pen had it.
    public struct Entry: Sendable, Hashable {
        public var at: Rational?
        public var gap: Rational?
        public var speed: Double?

        public init(at: Rational? = nil, gap: Rational? = nil, speed: Double? = nil) {
            self.at = at
            self.gap = gap
            self.speed = speed
        }
    }
}
