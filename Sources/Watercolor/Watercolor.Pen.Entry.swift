public import Rational

extension Watercolor.Pen {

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
