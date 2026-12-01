extension Watercolor {

    /// Something painted on a ``Watercolor/Sheet``: a value that makes its marks in `paint(on:)`.
    public protocol Painting {
        func paint(on sheet: inout Watercolor.Sheet)
    }
}

extension Watercolor.Sheet {

    /// Paints `painting` on this sheet.
    public mutating func paint(_ painting: some Watercolor.Painting) {
        painting.paint(on: &self)
    }

    /// Paints the paintings `content` declares on this sheet, in order.
    public mutating func paint(@Watercolor.Group.Builder _ content: () -> Watercolor.Group) {
        content().paint(on: &self)
    }
}
