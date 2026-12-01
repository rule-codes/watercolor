public import Picture
public import Rational

extension Watercolor.Wet {

    /// A single wet-on-wet drop spreading across the paper and optionally draining away.
    public struct Drop: Sendable, Hashable {
        public var center: Picture.Plane.Point<2>
        public var rx: Double
        public var ry: Double
        public var start: Rational?
        public var span: Rational
        /// When the drop begins draining back into the paper, or `nil` if it stays wet.
        public var sink: Rational?
        public var drain: Rational

        public init(
            _ center: Picture.Plane.Point<2>,
            rx: Double,
            ry: Double,
            start: Rational?,
            span: Rational,
            sink: Rational? = nil,
            drain: Rational = 0.8
        ) {
            self.center = center
            self.rx = rx
            self.ry = ry
            self.start = start
            self.span = span
            self.sink = sink
            self.drain = drain
        }
    }
}
