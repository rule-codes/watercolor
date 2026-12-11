extension Watercolor {

    public struct Strokes {
        public var marks: (inout Watercolor.Sheet) -> Void

        public init(_ marks: @escaping (inout Watercolor.Sheet) -> Void) {
            self.marks = marks
        }
    }
}

extension Watercolor.Strokes: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        marks(&sheet)
    }
}
