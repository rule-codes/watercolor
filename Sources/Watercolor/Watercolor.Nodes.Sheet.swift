extension Watercolor.Nodes {
    /// A sheet that does not change while a film runs: its paper, or a mask of its vignette.
    enum Sheet: Hashable, Sendable {
        case mask(Watercolor.Vignette.Mask)
        case paper(Watercolor.Paper)
    }
}
