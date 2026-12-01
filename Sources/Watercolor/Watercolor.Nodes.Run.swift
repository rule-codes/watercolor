extension Watercolor.Nodes {
    /// The numbers of a run's pieces and the pixels to a unit it is kept at.
    struct Run: Hashable, Sendable {
        let ids: [Int]
        let kept: Double
    }
}
