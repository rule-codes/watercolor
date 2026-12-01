import Numeric
public import Picture
import Threefry

extension Watercolor {

    /// A path along a spine, wide at one end and narrow at the other, with worn bands and edges drawn in.
    public struct Path: Watercolor.Painting, Hashable {
        public var spine: [Picture.Plane.Point<2>]
        public var near: Double
        public var far: Double
        public var tint: Picture.Color
        public var alpha: Double
        public var edges: Bool
        public var lift: Double

        public init(_ spine: [Picture.Plane.Point<2>], near: Double, far: Double, _ tint: Picture.Color, _ alpha: Double, edges: Bool = true, lift: Double = 0) {
            self.spine = spine
            self.near = near
            self.far = far
            self.tint = tint
            self.alpha = alpha
            self.edges = edges
            self.lift = lift
        }
    }
}

extension Watercolor.Path {
    public func paint(on sheet: inout Watercolor.Sheet) {
        let points = Picture.Plane.Polyline.catmullRom(spine, closure: .open, step: 4)
        let normals = Picture.Plane.Polyline.normals(of: points)
        let lengths = Picture.Plane.Polyline.lengths(of: points)
        let total = lengths.last ?? 1
        let outline = Picture.Plane.Polyline.ribbon(points) { along, whole in
            (near + (far - near) * Double.math.pow(along / whole, 0.7)) / 2
        }
        let left = Array(outline.prefix(points.count))
        let right = Array(outline.suffix(points.count).reversed())
        if lift > 0 {
            sheet.lift(shape: outline, strength: lift)
        }
        let plane: Watercolor.Plane = lift > 0 ? .front : .back
        sheet.wash(outline, tint, alpha * 0.85, on: plane, offset: 3, rag: 2, pool: 1.7, sampling: .linear, blots: 6)
        var random = Threefry.Generator(key: sheet.fresh())
        (0..<3).forEach { _ in
            let start = Int(random.index(below: UInt64(Swift.max(1, points.count - 20))))
            let end = Swift.min(points.count, start + Swift.max(12, Int(Double(points.count) * random.value(in: 0.15...0.35))))
            let half = (end - start) / 2
            let side = random.value(in: -0.25...0.25)
            let sub = Swift.stride(from: start, to: end, by: Swift.max(1, half / 3)).map { index -> Picture.Plane.Point<2> in
                let offset = normals[index].scaled(by: side * (near + (far - near) * lengths[index] / total))
                return points[index].translated(x: offset.x, y: offset.y)
            }
            if sub.count >= 2 {
                let t = lengths[start] / total
                let width = (near + (far - near) * Double.math.pow(t, 0.7)) * random.value(in: 0.35...0.6)
                sheet.band(sub, width: width, tint, alpha * random.value(in: 0.35...0.6), on: plane)
            }
        }
        if edges {
            sheet.line(Swift.stride(from: 0, to: left.count, by: 6).map { left[$0] }, width: 1.8, gaps: 0.7)
            sheet.line(Swift.stride(from: 0, to: right.count, by: 6).map { right[$0] }, width: 1.8, gaps: 0.7)
        }
    }
}
