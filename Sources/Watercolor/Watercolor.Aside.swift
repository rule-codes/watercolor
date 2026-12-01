extension Watercolor {

    /// A painting made aside from the sheet's run: the pen, the seed and the chance are as they were once it is
    /// done, so what follows starts where it would have without it. With `drawn` false its marks are set down at
    /// once, not drawn in by the pen.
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

    /// This painting made aside from the sheet's run, which goes on after it as if it had not been painted.
    public func aside() -> Watercolor.Aside<Self> {
        Watercolor.Aside(self)
    }

    /// This painting set down at once, not drawn in by the pen, aside from the sheet's run.
    public func undrawn() -> Watercolor.Aside<Self> {
        Watercolor.Aside(self, drawn: false)
    }
}
