public import Cardinal
import Easing
import Geometry
import Noise
import Numeric
public import Picture
public import Threefry
import Vector

extension Watercolor {

    public struct Wash: Sendable, Hashable {
        public var control: [Picture.Plane.Point<2>]
        public var tint: Picture.Color
        public var alpha: Double
        public var offset: Double
        public var rag: Double
        public var pool: Double
        public var blur: Double
        public var sampling: Watercolor.Contour.Sampling
        public var blots: Cardinal
        public var granulate: Double
        public var seed: Threefry.Key
        public var texture: Double
        public var kept: Double?
    }
}

extension Watercolor.Wash {

    public static func settling(of tint: Picture.Color) -> Double {
        let (red, green, blue) = (Double(tint.red), Double(tint.green), Double(tint.blue))
        let light = Swift.min(Swift.max(0.2126 * red + 0.7152 * green + 0.0722 * blue, 0), 1)
        let dark = 1 - light
        let heavy = 1.2 * Swift.min(dark, Self.fullest) - 0.8 * Swift.max(dark - Self.fullest, 0)
        return 0.4 + heavy + 0.8 * Swift.max(blue - red, 0) * (1 - Swift.max(dark - Self.fullest, 0))
    }

    static let fullest = 0.5

    public var granulation: Double { granulate * Self.settling(of: tint) }

    public static func tide(pool: Double, blur: Double) -> Double {
        guard pool > 0, blur > 0.8 else { return 0 }
        return 0.9 * pool * Swift.min(Swift.max((3 - blur) / 2, 0), 1)
    }

    public var element: Picture.Element? {
        let key = seed
        var random = Threefry.Generator(key: key)
        let shift = Vector<2, Double>(
            x: random.value(between: -offset, and: offset),
            y: random.value(between: -offset, and: offset)
        )
        var base = Watercolor.Contour.sample(control, sampling: sampling, closure: .closed, step: 3)
        for index in base.indices {
            base[index] = base[index].translated(x: shift.x, y: shift.y)
        }
        let edge = Picture.Rough.wobbled(base, amplitude: rag, wave: 38, seed: key)
        guard let shape = Picture.Plane.Path.polygon(vertices: edge), let first = base.first else { return nil }
        var content: [Picture.Element] = []
        let stains = Int(clamping: blots)
        content.reserveCapacity(6 + Swift.min(stains, 64))
        content.append(.fill(shape, .solid(tint.with(alpha: Float(alpha)))))
        let cx = base.reduce(0) { $0 + $1[0] } / Double(base.count)
        let cy = base.reduce(0) { $0 + $1[1] } / Double(base.count)
        let innerPoints = base.map { point in
            Picture.Plane.Point<2>([
                cx + (point[0] - cx) * 0.9 + random.value(between: -4, and: 4),
                cy + (point[1] - cy) * 0.9 + random.value(between: -4, and: 4),
            ])
        }
        let inner = Picture.Rough.wobbled(
            innerPoints,
            amplitude: rag * 2,
            wave: 55,
            seed: key.derived(3)
        )
        if let second = Picture.Plane.Path.polygon(vertices: inner) {
            content.append(.fill(second, .solid(tint.with(alpha: Float(alpha * 0.3)))))
            if pool > 0 {
                content.append(
                    .stroke(
                        second,
                        .solid(tint.with(alpha: Float(Swift.min(1, alpha * 0.35 * pool)))),
                        width: 1.6,
                        join: .round,
                        cap: .round
                    )
                )
            }
        }
        let minX = base.reduce(first[0]) { Swift.min($0, $1[0]) }
        let maxX = base.reduce(first[0]) { Swift.max($0, $1[0]) }
        let minY = base.reduce(first[1]) { Swift.min($0, $1[1]) }
        let maxY = base.reduce(first[1]) { Swift.max($0, $1[1]) }
        let span = Swift.max(maxX - minX, maxY - minY)
        for _ in Swift.stride(from: 0, to: stains, by: 1) {
            let point = Picture.Plane.Point<2>([
                random.value(between: minX, and: maxX),
                random.value(between: minY, and: maxY),
            ])
            let radius = random.value(between: 0.15, and: 0.4) * span
            content.append(
                .falloff(
                    tint.with(alpha: Float(alpha * random.value(between: 0.2, and: 0.5))),
                    center: point,
                    radius: radius,
                    core: 0.6
                )
            )
        }
        if pool > 0 {
            content.append(
                .stroke(
                    shape,
                    .solid(tint.with(alpha: Float(Swift.min(1, alpha * 0.55 * pool)))),
                    width: 7,
                    join: .round,
                    cap: .round
                )
            )
            content.append(
                .stroke(
                    shape,
                    .solid(tint.with(alpha: Float(Swift.min(1, alpha * 1.1 * pool)))),
                    width: 2.6,
                    join: .round,
                    cap: .round
                )
            )
        }
        content.append(.layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationIn)))
        let grained: [Picture.Effect] = [
            .grain(.init(seed: key.derived(1), amount: 0.2 * granulation, size: 2.5 * texture)),
            .grain(.init(seed: key.derived(2), amount: 0.14 * granulation, size: 8 * texture)),
            .blur(.init(deviation: blur)),
        ]
        let tide = Self.tide(pool: pool, blur: blur)
        var whole: [Picture.Element] = []
        whole.reserveCapacity(2)
        whole.append(.layer(Picture.Layer(Picture(content), effects: grained)))
        if tide > 0 {
            whole.append(
                .layer(
                    Picture.Layer(
                        [
                            .stroke(shape, .solid(tint.with(alpha: Float(Swift.min(1, alpha * tide)))), width: 2.6, join: .round, cap: .round),
                            .layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationIn)),
                        ],
                        effects: [.blur(.init(deviation: 0.6))]
                    )
                )
            )
        }
        let effects: [Picture.Effect] = [.displacement(.init(seed: key, frequency: 0.05 / texture, amplitude: 1.8 * texture))]
        guard let kept, let box = shape.boundingBox else {
            return .layer(Picture.Layer(Picture(whole), effects: effects, blend: .multiply))
        }
        let reach = 4 + 3 * blur + 6 * texture + 2 / kept
        let rectangle = Picture.Plane.Rectangle(
            llx: .quantized(box.llx.underlying - reach),
            lly: .quantized(box.lly.underlying - reach),
            urx: .quantized(box.urx.underlying + reach),
            ury: .quantized(box.ury.underlying + reach)
        )
        let own = Picture([.layer(Picture.Layer(Picture(whole), effects: effects))])
        return .layer(Picture.Layer([.image(own, in: rectangle, scale: kept)], blend: .multiply))
    }
}
