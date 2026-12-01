extension Watercolor.Sheet {

    /// Whether a painted band narrows toward its ends or keeps uniform width.
    public enum Taper: Sendable, Hashable {
        case tapered
        case uniform
    }
}
