extension Watercolor {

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
