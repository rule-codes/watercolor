import Numeric
public import Picture

extension Watercolor {

    public struct Placed<Content: Watercolor.Painting> {
        public var content: Content
        public var transform: Picture.Transform

        public init(_ content: Content, by transform: Picture.Transform) {
            self.content = content
            self.transform = transform
        }
    }
}

extension Watercolor.Placed: Equatable where Content: Equatable {}

extension Watercolor.Placed: Hashable where Content: Hashable {}

extension Watercolor.Placed: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        sheet.placed(by: transform) { $0.paint(inner: content) }
    }
}

extension Watercolor.Painting {

    public func placed(by transform: Picture.Transform) -> Watercolor.Placed<Self> {
        Watercolor.Placed(self, by: transform)
    }

    public func placed(at point: Picture.Plane.Point<2>, scale: Double = 1, facing: Double = 1, tilt: Angle.Radian.Value<Double> = .zero) -> Watercolor.Placed<Self> {
        placed(by: Picture.Transform(at: point, scale: scale, facing: facing, turn: tilt))
    }
}

extension Watercolor.Sheet {

    public mutating func placed(by transform: Picture.Transform, _ body: (inout Self) -> Void) {
        settle()
        let marks = Watercolor.Nodes.Marks(self)
        let held = kept
        kept = kept.map { Self.rung($0 * Self.stretch(transform)) }
        body(&self)
        settle()
        kept = held
        back = Self.held(back, from: marks.back, transform, nil)
        lifts = Self.held(lifts, from: marks.lifts, transform, nil)
        reserves = Self.held(reserves, from: marks.reserves, transform, nil)
        front = Self.held(front, from: marks.front, transform, nil)
        lights = Self.held(lights, from: marks.lights, transform, nil)
        glows = Self.held(glows, from: marks.glows, transform, nil)
        ink = Self.held(ink, from: marks.ink, transform, nil)
        faint = Self.held(faint, from: marks.faint, transform, nil)
        cuts = Self.held(cuts, from: marks.cuts, transform, nil)
    }
}

extension Watercolor.Placed: Swift.Sendable where Content: Swift.Sendable {}
