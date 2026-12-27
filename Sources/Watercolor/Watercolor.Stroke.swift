import Cardinal
import Easing
import Geometry
import Noise
import Numeric
public import Picture
public import Threefry
import Vector

extension Watercolor {

    public struct Stroke: Sendable, Hashable {
        public var control: [Picture.Plane.Point<2>]
        public var width: Double
        public var closure: Picture.Plane.Polyline.Closure
        public var sampling: Watercolor.Contour.Sampling
        public var gaps: Double
        public var weight: Watercolor.Sheet.Weight
        public var alpha: Double
        public var seed: Threefry.Key
        public var ink: Picture.Color
        public var dot: Double?
    }
}

extension Watercolor.Stroke {
    public var path: Path {
        let key = seed
        var random = Threefry.Generator(key: key)
        let strokeWidth = width * 1.22
        var points = Watercolor.Contour.sample(control, sampling: sampling, closure: closure, step: 1.6)
        if closure == .closed, points.count > 8 {
            let start = Swift.max(0, random.index(below: points.count))
            let over = Swift.max(3, points.count.portion(random.value(between: 0.02, and: 0.06)))
            var turned: [Picture.Plane.Point<2>] = []
            turned.reserveCapacity(points.count &+ over)
            let head = points.dropFirst(start)
            turned += head
            turned += points.prefix(start)
            turned += head.prefix(over)
            turned += points.prefix(Swift.max(over &- head.count, 0))
            points = turned
        }
        points = Picture.Rough.wobbled(points, amplitude: 1.6 + strokeWidth * 0.35, wave: 52, seed: key)
        points = Picture.Rough.wobbled(points, amplitude: 0.7, wave: 9, seed: key.derived(5))
        points = Picture.Rough.wobbled(points, amplitude: 0.35, wave: 3.5, seed: key.derived(6))
        let distances = Picture.Plane.Polyline.lengths(of: points)
        return Path(points: points, distances: distances, total: distances.last ?? 0, random: random)
    }

    var laid: Path {
        dot == nil ? path : Path(points: [], distances: [], total: 1, random: Threefry.Generator(key: seed))
    }

    func whole(along path: Path) -> [Piece] {
        dot == nil ? pieces(along: path, shown: 1) : [spot].compactMap(\.self)
    }

    public func pieces(along path: Path, shown: Double) -> [Piece] {
        let key = seed
        var random = path.random
        let (points, distances, total) = (path.points, path.distances, path.total)
        let strokeWidth = width * 1.22
        var pieces: [Piece] = []
        let reach = shown * total
        var runs: [(start: Int, end: Int)] = []
        var from = 0
        var nextBreak = random.value(between: 25, and: 110)
        var cursor = 0
        var spacing: Double?
        while cursor < distances.count {
            if let held = spacing {
                nextBreak = distances[cursor] + held
                spacing = nil
            }
            if gaps > 0, distances[cursor] > nextBreak, distances[cursor] < total - 12 {
                let gap = distances[cursor] + random.value(between: 2, and: 5.5)
                if random.occurs(probability: gaps) {
                    runs.append((from, cursor))
                    while cursor < distances.count, distances[cursor] < gap {
                        cursor += 1
                    }
                    from = cursor
                }
                spacing = random.value(between: 28, and: 120)
                continue
            }
            cursor += 1
        }
        runs.append((from, points.count))
        let pressureNoise = Noise<1, Double>(seed: key.derived(9))
        let fineNoise = Noise<1, Double>(seed: key.derived(11))
        var pressureCache = Noise<1, Double>.Cache()
        var fineCache = Noise<1, Double>.Cache()
        for run in runs {
            let part = points.prefix(Swift.max(0, run.end)).dropFirst(Swift.max(0, run.start))
            guard part.count >= 2 else { continue }
            guard let begun = distances.dropFirst(Swift.max(0, run.start)).first, begun < reach else { break }
            let segment = Array(part)
            let normals = Picture.Plane.Polyline.normals(of: segment)
            let length = Picture.Plane.Polyline.lengths(of: segment).reduce(0) { $1 }
            let shownLength = reach - begun
            let whole = shownLength >= length
            let drawn = whole ? segment : Picture.Plane.Polyline.prefix(segment, length: shownLength)
            let outline = Picture.Plane.Polyline.ribbon(drawn) { along, _ in
                let pressure =
                    0.72 + 0.55 * pressureNoise.value(at: along / 24, cache: &pressureCache)
                    + 0.18 * fineNoise.value(at: along / 4, cache: &fineCache)
                let startTaper = Easing<Double>.smoothstep(from: 0, to: 9, at: along)
                let endTaper = Easing<Double>.smoothstep(from: 0, to: 12, at: length - along)
                return Swift.max(0.35, strokeWidth / 2 * pressure * (0.3 + 0.7 * startTaper * endTaper))
            }
            if let shape = Picture.Plane.Path.polygon(vertices: outline) {
                let element = Picture.Element.fill(shape, .solid(ink.with(alpha: Float(alpha * random.value(between: 0.85, and: 1)))))
                pieces.append(Piece(weight: weight, element: element, points: outline[0...]))
            }
            if weight == .ink, strokeWidth > 1.5, length > 30, random.occurs(probability: 0.5) {
                let start = Swift.max(0, random.index(below: segment.count / 2))
                let length = Swift.max(8, segment.count.portion(random.value(between: 0.15, and: 0.4)))
                let shift = random.value(between: 1.2, and: 2.6) * (random.occurs(probability: 0.5) ? 1 : -1)
                let echoSource = zip(segment.dropFirst(start).prefix(length), normals.dropFirst(start)).map { point, normal in
                    point.translated(x: normal.x * shift, y: normal.y * shift)
                }
                let again = Picture.Rough.wobbled(
                    echoSource,
                    amplitude: 0.8,
                    wave: 20,
                    seed: key.derived(17)
                )
                let echo = Picture.Plane.Polyline.ribbon(again) { along, total in
                    let startTaper = Easing<Double>.smoothstep(from: 0, to: 8, at: along)
                    let endTaper = Easing<Double>.smoothstep(from: 0, to: 8, at: total - along)
                    return Swift.max(0.3, strokeWidth * 0.32 * (0.3 + 0.7 * startTaper * endTaper))
                }
                if shown >= 1, let shape = Picture.Plane.Path.polygon(vertices: echo) {
                    pieces.append(Piece(weight: .faint, element: .fill(shape, .solid(ink.with(alpha: Float(alpha * 0.6)))), points: echo[0...]))
                }
            }
            if !whole { break }
        }
        return pieces
    }

    public var spot: Piece? {
        dot.flatMap { radius in control.first.flatMap { center in spot(at: center, radius: radius) } }
    }

    func spot(at center: Picture.Plane.Point<2>, radius: Double) -> Piece? {
        let key = seed
        let turn = Threefry.Draws(key: key, item: 1).unit(at: 0, as: Double.self) * 6
        let ring = Picture.Plane.Ellipse.points(center: center, rx: radius, ry: radius * 0.9, count: 7, turn: turn)
        let smooth = Picture.Plane.Polyline.spline(ring, closure: .closed, step: 0.5)
        let points = Picture.Rough.wobbled(smooth, amplitude: radius * 0.15, wave: 3, seed: key)
        return Picture.Plane.Path.polygon(vertices: points).map { shape in
            Piece(weight: .ink, element: .fill(shape, .solid(ink.with(alpha: Float(alpha)))), points: points[0...])
        }
    }
}
