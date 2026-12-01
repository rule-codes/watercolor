extension Watercolor.Contour {

    /// How a sequence of control points is sampled before organic perturbation.
    public enum Sampling: Sendable, Hashable {
        case smooth
        case linear
    }
}
