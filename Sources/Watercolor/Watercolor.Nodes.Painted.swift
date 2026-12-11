extension Watercolor.Nodes {

    public struct Painted: Hashable {
        let value: AnyHashable
        let type: ObjectIdentifier

        public init<Painting: Watercolor.Painting & Hashable>(_ painting: Painting) {
            self.value = AnyHashable(painting)
            self.type = ObjectIdentifier(Painting.self)
        }
    }
}
