public import Picture
import Threefry

extension Watercolor.Stroke {
    public struct Path: Sendable {
        public let points: [Picture.Plane.Point<2>]
        public let distances: [Double]
        public let total: Double
        let random: Threefry.Generator
    }
}
