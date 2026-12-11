import Picture

extension Watercolor.Sheet {
    struct Run: Sendable {
        var start: Int
        var ids: [Int]
        var box: SIMD4<Double>
        var first: Picture.Element
        var last: Picture.Element
    }
}
