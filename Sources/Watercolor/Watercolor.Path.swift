import Numeric
public import Picture
import Threefry

extension Watercolor {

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
        let points = Picture.Plane.Polyline.spline(spine, closure: .open, step: 4)
        let normals = Picture.Plane.Polyline.normals(of: points)
        let lengths = Picture.Plane.Polyline.lengths(of: points)
        let total = lengths.last ?? 1
        let outline = Picture.Plane.Polyline.ribbon(points) { along, whole in
            (near + (far - near) * Double.math.pow(along / whole, 0.7)) / 2
        }
        if lift > 0 {
            sheet.lift(shape: outline, strength: lift)
        }
        let plane: Watercolor.Plane = lift > 0 ? .front : .back
        sheet.wash(outline, tint, alpha * 0.85, on: plane, offset: 3, rag: 2, pool: 1.7, sampling: .linear, blots: 6)
        var random = Threefry.Generator(key: sheet.fresh())
        for _ in (0..<3) {
            let start = Swift.max(0, random.index(below: points.count - 20))
            let part = points.dropFirst(start).prefix(Swift.max(12, points.count.portion(random.value(between: 0.15, and: 0.35))))
            let sway = random.value(between: -0.25, and: 0.25)
            let sides = zip(normals.dropFirst(start), lengths.dropFirst(start))
            let sub = Self.every(part.count / 6, of: zip(part, sides)) { point, side in
                let offset = side.0.scaled(by: sway * (near + (far - near) * side.1 / total))
                return point.translated(x: offset.x, y: offset.y)
            }
            if sub.count >= 2, let begun = lengths.dropFirst(start).first {
                let t = begun / total
                let width = (near + (far - near) * Double.math.pow(t, 0.7)) * random.value(between: 0.35, and: 0.6)
                sheet.band(sub, width: width, tint, alpha * random.value(between: 0.35, and: 0.6), on: plane)
            }
        }
        if edges {
            sheet.line(Self.every(6, of: outline.prefix(points.count)) { $0 }, width: 1.8, gaps: 0.7)
            sheet.line(Self.every(6, of: outline.reversed().prefix(points.count)) { $0 }, width: 1.8, gaps: 0.7)
        }
    }

    static func every<Each>(_ step: Int, of each: some Swift.Sequence<Each>, _ point: (Each) -> Picture.Plane.Point<2>) -> [Picture.Plane.Point<2>] {
        let step = Swift.max(1, step)
        var points: [Picture.Plane.Point<2>] = []
        points.reserveCapacity((each.underestimatedCount &+ step &- 1) / step)
        for (place, element) in each.enumerated() where place % step == 0 { points.append(point(element)) }
        return points
    }
}

extension Watercolor.Path: Swift.Sendable {}
