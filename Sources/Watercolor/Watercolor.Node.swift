extension Watercolor {

    public struct Node {
        public var key: Watercolor.Nodes.Painted?
        var marks: (inout Watercolor.Sheet) -> Void

        public init(_ painting: some Watercolor.Painting) {
            self.key = nil
            self.marks = { sheet in painting.paint(on: &sheet) }
        }

        public init<Painting: Watercolor.Painting & Hashable>(_ painting: Painting) {
            self.key = Watercolor.Nodes.Painted(painting)
            self.marks = { sheet in sheet.reuse(painting) }
        }
    }
}

extension Watercolor.Node: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        marks(&sheet)
    }
}
