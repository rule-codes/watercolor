extension Watercolor.Vignette {

    /// What one mask of a vignette is made from, on a paper.
    struct Mask: Sendable, Hashable {
        var vignette: Watercolor.Vignette
        var grow: Double
        var soft: Double
        var paper: Watercolor.Paper
    }
}
