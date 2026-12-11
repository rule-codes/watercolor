extension Watercolor {

    public protocol Question: Sendable {
        var holds: Bool { get }
    }
}
