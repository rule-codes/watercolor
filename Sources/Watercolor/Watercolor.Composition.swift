extension Watercolor {

    /// A painting made of other paintings: it declares its parts in `body` and is painted by painting them in order.
    public protocol Composition: Watercolor.Painting {
        associatedtype Body: Watercolor.Painting

        @Watercolor.Group.Builder var body: Body { get }
    }
}

extension Watercolor.Composition {
    public func paint(on sheet: inout Watercolor.Sheet) {
        body.paint(on: &sheet)
    }
}
