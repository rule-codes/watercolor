extension Watercolor {

    /// A painting whose marks are made directly on the sheet: the place for strokes that have no name.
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
