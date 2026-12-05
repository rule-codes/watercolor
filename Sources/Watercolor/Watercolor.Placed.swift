import Numeric
public import Picture

extension Watercolor {

    /// A painting painted in a space of its own and put where it belongs by a transform. What it paints does not
    /// depend on where it is put, so a painting that only moves is the painting painted before, moved.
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

    /// This painting painted in a space of its own and put on the sheet by `transform`.
    public func placed(by transform: Picture.Transform) -> Watercolor.Placed<Self> {
        Watercolor.Placed(self, by: transform)
    }

    /// This painting painted around the origin and put at `point`, `scale` times its size, tilted about it, and facing
    /// the other way for a `facing` of -1: a painting that faces the other way tilts the other way too.
    public func placed(at point: Picture.Plane.Point<2>, scale: Double = 1, facing: Double = 1, tilt: Angle.Radian.Value<Double> = .zero) -> Watercolor.Placed<Self> {
        placed(by: Picture.Transform(at: point, scale: scale, facing: facing, turn: tilt))
    }
}

extension Watercolor.Sheet {

    /// Runs `body` in a space of its own, put on the sheet by `transform`.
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
