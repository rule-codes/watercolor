import Picture

extension Watercolor.Sheet {
    /// Settled pieces that follow one another at the end of a pass: where they start, their numbers, the box
    /// around them, and the first and last as they were put, to tell whether they still stand there.
    struct Run: Sendable {
        var start: Int
        var ids: [Int]
        var box: SIMD4<Double>
        var first: Picture.Element
        var last: Picture.Element
    }
}
