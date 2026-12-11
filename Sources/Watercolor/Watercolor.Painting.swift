extension Watercolor {

    public protocol Painting {
        func paint(on sheet: inout Watercolor.Sheet)
    }
}

extension Watercolor.Sheet {

    public mutating func paint(_ painting: some Watercolor.Painting) {
        painting.paint(on: &self)
    }

    public mutating func paint(@Watercolor.Group.Builder _ content: () -> Watercolor.Group) {
        content().paint(on: &self)
    }
}
