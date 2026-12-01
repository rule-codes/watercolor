public import Picture
import Threefry

extension Watercolor.Stroke {
    /// A stroke's wobbled path, the lengths along it, and its chances as they stand once the path is laid.
    public struct Path: Sendable {
        public let points: [Picture.Plane.Point<2>]
        public let distances: [Double]
        public let total: Double
        let random: Threefry.Generator
    }
}
