extension Watercolor {

    /// One painting of a group. A painting that is `Hashable` is a node the sheet can reuse: where it was painted
    /// before from equal inputs, its marks are handed back without painting. Any other always paints.
    public struct Node {
        /// What the node is compared by; nil for a node that always paints.
        public var key: Watercolor.Nodes.Painted?
        var marks: (inout Watercolor.Sheet) -> Void

        /// A node that always paints.
        public init(_ painting: some Watercolor.Painting) {
            self.key = nil
            self.marks = { sheet in painting.paint(on: &sheet) }
        }

        /// A node reused where it was painted before from equal inputs.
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
