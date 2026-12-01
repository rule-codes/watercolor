extension Watercolor {

    /// Paintings painted one after another, as a result builder collects them.
    public struct Group {
        public var parts: [Watercolor.Node]

        public init(_ parts: [Watercolor.Node] = []) {
            self.parts = parts
        }
    }
}

extension Watercolor.Group {
    public init(@Watercolor.Group.Builder _ content: () -> Watercolor.Group) {
        self = content()
    }

    public init(_ painting: some Watercolor.Painting) {
        self.init([Watercolor.Node(painting)])
    }

    public init<Painting: Watercolor.Painting & Hashable>(_ painting: Painting) {
        self.init([Watercolor.Node(painting)])
    }
}

extension Watercolor.Group: Watercolor.Painting {
    public func paint(on sheet: inout Watercolor.Sheet) {
        for part in parts {
            sheet.settle()
            part.paint(on: &sheet)
        }
        sheet.settle()
    }
}
