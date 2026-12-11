extension Watercolor.Nodes {
    enum Sheet: Hashable, Sendable {
        case mask(Watercolor.Vignette.Mask)
        case paper(Watercolor.Paper)
    }
}
