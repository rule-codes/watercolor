extension Watercolor {

    /// A painting run in wet: its marks appear where the wet has spread and go where it has sunk.
    public struct Soaked<Content: Watercolor.Painting> {
        public var content: Content
        public var wet: Watercolor.Wet

        public init(_ content: Content, wet: Watercolor.Wet) {
            self.content = content
            self.wet = wet
        }
    }
}

extension Watercolor.Soaked: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        sheet.plane(Picture.Transform.translation(x: 0, y: 0), wet: wet, texture: sheet.texture) { sheet in
            sheet.paint(inner: content)
        }
    }
}

extension Watercolor.Painting {

    /// This painting run in `wet`.
    public func wet(_ wet: Watercolor.Wet) -> Watercolor.Soaked<Self> {
        Watercolor.Soaked(self, wet: wet)
    }
}
