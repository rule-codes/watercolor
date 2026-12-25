public import Picture
internal import Product_Macro

extension Watercolor {

    @Memberwise
    public struct Glint: Watercolor.Painting {
        public var at: Picture.Plane.Point<2>
        public var strength: Double
        public var radius: Double
        public var tint: Picture.Color
        public var core: Double = 0.4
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
