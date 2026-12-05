extension Watercolor.Paper {

    /// Whether a painting is composited over its paper or over nothing.
    public enum Laying: Sendable, Hashable {
        /// Composited over its paper: its washes darken the paper's colour.
        case laid
        /// Composited over nothing: the picture is transparent where the paint is not, and its washes keep their
        /// own colour, for a painting shown on a ground of its viewer's own.
        case omitted
    }
}
