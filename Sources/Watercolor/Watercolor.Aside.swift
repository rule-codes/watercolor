extension Watercolor {

    public struct Aside<Content: Watercolor.Painting> {
        public var content: Content
        public var drawn: Bool

        public init(_ content: Content, drawn: Bool = true) {
            self.content = content
            self.drawn = drawn
        }
    }
}

extension Watercolor.Aside: Equatable where Content: Equatable {}

extension Watercolor.Aside: Hashable where Content: Hashable {}

extension Watercolor.Aside: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        sheet.isolated { sheet in
            if !drawn { sheet.pen.clock = nil }
            content.paint(on: &sheet)
        }
    }
}

extension Watercolor.Painting {

    public func aside() -> Watercolor.Aside<Self> {
        Watercolor.Aside(self)
    }

    public func undrawn() -> Watercolor.Aside<Self> {
        Watercolor.Aside(self, drawn: false)
    }
}

extension Watercolor.Aside: Swift.Sendable where Content: Swift.Sendable {}
