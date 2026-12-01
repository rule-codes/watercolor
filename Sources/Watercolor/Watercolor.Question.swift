extension Watercolor {

    /// Something a painting asked of the frame while it painted, with the answer it got. A painting is reused only
    /// on a frame that answers every question it asked as the frame it was painted on did.
    public protocol Question: Sendable {
        /// Whether the frame in scope answers as the frame the question was asked on did.
        var holds: Bool { get }
    }
}
