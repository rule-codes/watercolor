public import Picture

extension Watercolor {

    public struct Glint: Watercolor.Painting {
        public var at: Picture.Plane.Point<2>
        public var strength: Double
        public var radius: Double
        public var tint: Picture.Color
        public var core: Double

        public init(at: Picture.Plane.Point<2>, strength: Double, radius: Double, tint: Picture.Color, core: Double = 0.4) {
            self.at = at
            self.strength = strength
            self.radius = radius
            self.tint = tint
            self.core = core
        }
    }
}

extension Watercolor.Glint {
    public func paint(on s: inout Watercolor.Sheet) {
        s.light(at, tint.with(alpha: Float(strength)), radius: radius, core: core)
    }
}

extension Watercolor.Glint: Swift.Sendable {}
extension Watercolor.Glint: Swift.Equatable {}
extension Watercolor.Glint: Swift.Hashable {}
