public import Picture

extension Watercolor.Stroke {
    public struct Piece: Sendable {
        public let weight: Watercolor.Sheet.Weight
        public let element: Picture.Element
        public let box: SIMD4<Double>

        init(weight: Watercolor.Sheet.Weight, element: Picture.Element, points: ArraySlice<Picture.Plane.Point<2>>) {
            self.weight = weight
            self.element = element
            var box = SIMD4<Double>(.infinity, .infinity, -.infinity, -.infinity)
            for point in points {
                box = SIMD4(Swift.min(box.x, point[0]), Swift.min(box.y, point[1]), Swift.max(box.z, point[0]), Swift.max(box.w, point[1]))
            }
            self.box = box
        }
    }
}

extension Watercolor.Stroke.Piece: Swift.Equatable {}
extension Watercolor.Stroke.Piece: Swift.Hashable {}
