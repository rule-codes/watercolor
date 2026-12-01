public import Picture

extension Watercolor {

    /// A soft shadow on the ground under something.
    public struct Shadow: Watercolor.Painting, Hashable {
        public var at: Picture.Plane.Point<2>
        public var rx: Double
        public var ry: Double
        public var strength: Double
        public var tint: Picture.Color

        public init(under at: Picture.Plane.Point<2>, rx: Double, ry: Double = 12, strength: Double = 0.12, tint: Picture.Color) {
            self.at = at
            self.rx = rx
            self.ry = ry
            self.strength = strength
            self.tint = tint
        }
    }
}

extension Watercolor.Shadow {
    public func paint(on s: inout Watercolor.Sheet) {
        s.wash(Picture.Plane.Ellipse.points(center: at, rx: rx, ry: ry, count: 10), tint, strength, on: .front, offset: 2, rag: 1, pool: 0.4, blur: 2, blots: 0)
    }
}
