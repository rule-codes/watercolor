extension Watercolor.Sheet {
    /// What happens to the paint under a part as it is painted: cut away, or kept to show through.
    public enum Under: Sendable, Hashable {
        case cut
        case kept
    }
}
