import Cardinal
import Easing
import Geometry
import Noise
import Numeric
public import Picture
public import Threefry
import Vector

extension Watercolor {

    /// Everything one pen line is drawn from, but how far the pen has come: its path, width and manner, the seed
    /// of its chances and the ink. Equal strokes are laid alike, and drawn whole they make the same pieces.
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
        /// A dot's radius, for a stroke that is a dot at its one control point; nil for a line.
        public var dot: Double?
    }
}

extension Watercolor.Stroke {
    /// The stroke's path, laid: sampled, turned to start anywhere when closed, and wobbled three times.
    public var path: Path {
        let key = seed
        var random = Threefry.Generator(key: key)
        let strokeWidth = width * 1.22
        var points = Watercolor.Contour.sample(control, sampling: sampling, closure: closure, step: 1.6)
        if closure == .closed, points.count > 8 {
            let start = Int(random.index(below: UInt64(points.count)))
            let over = Swift.max(3, Int(Double(points.count) * random.value(in: 0.02...0.06)))
            let turned = Array(points[start...] + points[..<start])
            points = turned + Array(turned.prefix(over))
        }
        points = Picture.Rough.wobbled(points, amplitude: 1.6 + strokeWidth * 0.35, wave: 52, seed: key)
        points = Picture.Rough.wobbled(points, amplitude: 0.7, wave: 9, seed: key.derived(5))
        points = Picture.Rough.wobbled(points, amplitude: 0.35, wave: 3.5, seed: key.derived(6))
        let distances = Picture.Plane.Polyline.lengths(of: points)
        return Path(points: points, distances: distances, total: distances.last ?? 0, random: random)
    }

    /// The stroke's path, laid; a dot's has no points.
    var laid: Path {
        dot == nil ? path : Path(points: [], distances: [], total: 1, random: Threefry.Generator(key: seed))
    }

    /// The pieces of the stroke drawn whole along its laid path.
    func whole(along path: Path) -> [Piece] {
        dot == nil ? pieces(along: path, shown: 1) : (spot.map { [$0] } ?? [])
    }

    /// The pieces of the stroke along its laid path with the pen `shown` of the way, from 0 to 1.
    public func pieces(along path: Path, shown: Double) -> [Piece] {
        let key = seed
        var random = path.random
        let (points, distances, total) = (path.points, path.distances, path.total)
        let strokeWidth = width * 1.22
        var pieces: [Piece] = []
        let reach = shown * total
        var runs: [Range<Int>] = []
        var from = 0
        var nextBreak = random.value(in: 25...110)
        var cursor = 0
        let lastIndex = points.index(before: points.endIndex)
        while cursor < points.count {
            if gaps > 0, distances[cursor] > nextBreak, distances[cursor] < total - 12 {
                let gap = random.value(in: 2...5.5)
                if random.occurs(probability: gaps) {
                    runs.append(from..<cursor)
                    var advance = cursor
                    while advance < points.count, distances[advance] < distances[cursor] + gap {
                        advance += 1
                    }
                    from = advance
                    cursor = advance
                }
                nextBreak = distances[Swift.min(cursor, lastIndex)] + random.value(in: 28...120)
                continue
            }
            cursor += 1
        }
        runs.append(from..<points.count)
        let pressureNoise = Noise<1, Double>(seed: key.derived(9))
        let fineNoise = Noise<1, Double>(seed: key.derived(11))
        var pressureCache = Noise<1, Double>.Cache()
        var fineCache = Noise<1, Double>.Cache()
        for run in runs where run.count >= 2 {
            guard distances[run.lowerBound] < reach else { break }
            let segment = Array(points[run])
            let normals = Picture.Plane.Polyline.normals(of: segment)
            let length = Picture.Plane.Polyline.lengths(of: segment).last ?? 0
            let shownLength = reach - distances[run.lowerBound]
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
                let element = Picture.Element.fill(shape, .solid(ink.with(alpha: Float(alpha * random.value(in: 0.85...1)))))
                pieces.append(Piece(weight: weight, element: element, points: outline[...]))
            }
            if weight == .ink, strokeWidth > 1.5, length > 30, random.occurs(probability: 0.5) {
                let start = Int(random.index(below: UInt64(Swift.max(1, segment.count / 2))))
                let end = Swift.min(segment.count, start + Swift.max(8, Int(Double(segment.count) * random.value(in: 0.15...0.4))))
                let shift = random.value(in: 1.2...2.6) * (random.occurs(probability: 0.5) ? 1 : -1)
                let echoSource = (start..<end).map { index in
                    segment[index].translated(x: normals[index].x * shift, y: normals[index].y * shift)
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
                    pieces.append(Piece(weight: .faint, element: .fill(shape, .solid(ink.with(alpha: Float(alpha * 0.6)))), points: echo[...]))
                }
            }
            if !whole { break }
        }
        return pieces
    }

    /// The one piece of a dot: a small wobbled ring, filled.
    public var spot: Piece? {
        guard let radius = dot, let center = control.first else { return nil }
        let key = seed
        let turn = Threefry.Draws(key: key, item: 1).unit(at: 0, as: Double.self) * 6
        let ring = Picture.Plane.Ellipse.points(center: center, rx: radius, ry: radius * 0.9, count: 7, turn: turn)
        let smooth = Picture.Plane.Polyline.catmullRom(ring, closure: .closed, step: 0.5)
        let points = Picture.Rough.wobbled(smooth, amplitude: radius * 0.15, wave: 3, seed: key)
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return nil }
        return Piece(weight: .ink, element: .fill(shape, .solid(ink.with(alpha: Float(alpha)))), points: points[...])
    }
}
