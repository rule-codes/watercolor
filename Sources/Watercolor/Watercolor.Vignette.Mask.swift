extension Watercolor.Vignette {

    struct Mask: Sendable, Hashable {
        var vignette: Watercolor.Vignette
        var grow: Double
        var soft: Double
        var paper: Watercolor.Paper
        var boundary = false
    }
}
