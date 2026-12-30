extension Watercolor {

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

    public func wet(_ wet: Watercolor.Wet) -> Watercolor.Soaked<Self> {
        Watercolor.Soaked(self, wet: wet)
    }
}

extension Watercolor.Soaked: Swift.Sendable where Content: Swift.Sendable {}
extension Watercolor.Soaked: Swift.Equatable where Content: Swift.Equatable {}
extension Watercolor.Soaked: Swift.Hashable where Content: Swift.Hashable {}
