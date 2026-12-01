extension Watercolor.Sheet {

    /// Which ink pass receives a drawn stroke.
    public enum Weight: Sendable, Hashable {
        case ink
        case faint
    }
}
