extension Watercolor.Vignette {

    /// What one mask of a vignette is made from, on a paper.
    struct Mask: Sendable, Hashable {
        var vignette: Watercolor.Vignette
        var grow: Double
        var soft: Double
        var paper: Watercolor.Paper
        /// Whether it is the vignette's rim and not the whole of it.
        var rim = false
    }
}
