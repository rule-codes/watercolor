public import Rational

extension Watercolor {

    public struct Entered<Content: Watercolor.Painting> {
        public var content: Content
        public var entry: Watercolor.Pen.Entry

        public init(_ content: Content, entry: Watercolor.Pen.Entry) {
            self.content = content
            self.entry = entry
        }
    }
}

extension Watercolor.Entered: Equatable where Content: Equatable {}

extension Watercolor.Entered: Hashable where Content: Hashable {}

extension Watercolor.Entered: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        let held = (sheet.pen.gap, sheet.pen.speed)
        if let at = entry.at { sheet.pen.at = at }
        if let gap = entry.gap { sheet.pen.gap = gap }
        if let speed = entry.speed { sheet.pen.speed = speed }
        content.paint(on: &sheet)
        (sheet.pen.gap, sheet.pen.speed) = held
    }
}

extension Watercolor.Painting {

    public func pen(_ entry: Watercolor.Pen.Entry) -> Watercolor.Entered<Self> {
        Watercolor.Entered(self, entry: entry)
    }

    public func pen(_ seconds: Rational) -> Watercolor.Entered<Self> {
        pen(Watercolor.Pen.Entry(at: seconds))
    }

    public func pen(gap: Rational? = nil, speed: Double? = nil) -> Watercolor.Entered<Self> {
        pen(Watercolor.Pen.Entry(gap: gap, speed: speed))
    }
}

extension Watercolor.Entered: Swift.Sendable where Content: Swift.Sendable {}
