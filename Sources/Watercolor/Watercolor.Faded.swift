import Picture

extension Watercolor {

    public struct Faded<Content: Watercolor.Painting>: Watercolor.Painting {
        public var content: Content
        public var shown: Double

        public init(_ content: Content, shown: Double) {
            self.content = content
            self.shown = shown
        }
    }
}

extension Watercolor.Faded {
    public func paint(on s: inout Watercolor.Sheet) {
        guard shown > 0.01 else { return }
        s.settle()
        let marks = Watercolor.Nodes.Marks(s)
        content.paint(on: &s)
        s.settle()
        guard shown < 0.99 else { return }
        s.back = Self.faded(s.back, from: marks.back, shown)
        s.front = Self.faded(s.front, from: marks.front, shown)
        s.lifts = Self.faded(s.lifts, from: marks.lifts, shown)
        s.reserves = Self.faded(s.reserves, from: marks.reserves, shown)
        s.lights = Self.faded(s.lights, from: marks.lights, shown)
        s.glows = Self.faded(s.glows, from: marks.glows, shown)
        s.ink = Self.faded(s.ink, from: marks.ink, shown)
        s.faint = Self.faded(s.faint, from: marks.faint, shown)
        s.cuts = Self.faded(s.cuts, from: marks.cuts, shown)
    }

    static func faded(_ list: [Picture.Element], from mark: Int, _ shown: Double) -> [Picture.Element] {
        guard list.count > mark else { return list }
        var faded: [Picture.Element] = []
        faded.reserveCapacity(mark + 1)
        faded += list[..<mark]
        faded.append(.layer(Picture.Layer(Picture(Array(list[mark...])), opacity: Float(shown))))
        return faded
    }
}

extension Watercolor.Faded: Swift.Sendable where Content: Swift.Sendable {}
extension Watercolor.Faded: Swift.Equatable where Content: Swift.Equatable {}
extension Watercolor.Faded: Swift.Hashable where Content: Swift.Hashable {}
