public import Picture

extension Watercolor {

    /// The paper tint, ink pigment, and warm glow palette of a watercolor painting.
    public struct Medium: Sendable, Hashable {
        public var paper: Picture.Color
        public var ink: Picture.Color
        public var glow: [Picture.Color]

        public init(paper: Picture.Color, ink: Picture.Color, glow: [Picture.Color]) {
            self.paper = paper
            self.ink = ink
            self.glow = glow
        }
    }
}
