public import Picture

extension Watercolor.Stroke {
    /// One filled piece of a stroke: the pass it goes to, its element, and the box around it as left, top,
    /// right, bottom.
    public struct Piece: Sendable {
        public let weight: Watercolor.Sheet.Weight
        public let element: Picture.Element
        public let box: SIMD4<Double>

        init(weight: Watercolor.Sheet.Weight, element: Picture.Element, points: ArraySlice<Picture.Plane.Point<2>>) {
            self.weight = weight
            self.element = element
            var box = SIMD4<Double>(.infinity, .infinity, -.infinity, -.infinity)
            for point in points {
                box = SIMD4(Swift.min(box[0], point[0]), Swift.min(box[1], point[1]), Swift.max(box[2], point[0]), Swift.max(box[3], point[1]))
            }
            self.box = box
        }
    }
}
