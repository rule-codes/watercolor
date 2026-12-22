public import Picture

extension Watercolor {

    public struct Glow: Watercolor.Painting {
        public var at: Picture.Plane.Point<2>
        public var radius: Double
        public var strength: Double

        public init(at: Picture.Plane.Point<2>, radius: Double, strength: Double) {
            self.at = at
            self.radius = radius
            self.strength = strength
        }
    }
}

extension Watercolor.Glow {
    public func paint(on s: inout Watercolor.Sheet) {
        guard strength > 0 else { return }
        s.glow(at, radius: radius, strength: strength)
    }
}

extension Watercolor.Glow: Swift.Sendable {}
extension Watercolor.Glow: Swift.Equatable {}
extension Watercolor.Glow: Swift.Hashable {}
