public import Cardinal
import Easing
import Geometry
import Noise
import Numeric
public import Picture
public import Threefry
import Vector

extension Watercolor {

    /// Everything one wash is painted from: its outline, pigment and manner, the seed of its chances, the texture
    /// of its plane and the pixels to a unit it is kept at. Equal washes paint the same element.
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

    /// How readily a pigment of `tint` gathers into grains as it dries, about 1 for a middling one: a dark or a
    /// blue pigment is heavy and settles, a light or a yellow one stays where the water left it. The darkness
    /// counts up to a middling dark and less again beyond it: a wash as dark as a night sky is so full of
    /// pigment that its grains close up, and a grain that kept growing with the dark would speckle it.
    public static func settling(of tint: Picture.Color) -> Double {
        let (red, green, blue) = (Double(tint.red), Double(tint.green), Double(tint.blue))
        let light = Swift.min(Swift.max(0.2126 * red + 0.7152 * green + 0.0722 * blue, 0), 1)
        let dark = 1 - light
        let heavy = 1.2 * Swift.min(dark, Self.fullest) - 0.8 * Swift.max(dark - Self.fullest, 0)
        return 0.4 + heavy + 0.8 * Swift.max(blue - red, 0) * (1 - Swift.max(dark - Self.fullest, 0))
    }

    /// The darkness at which a pigment grains most.
    static let fullest = 0.5

    /// How strongly this wash is grained: what was asked of it, by how its pigment settles.
    public var granulation: Double { granulate * Self.settling(of: tint) }

    /// How strong the fine line is that the wash dried with at its edge, as a share of its own strength: by how
    /// much it pools, and less the softer it was laid, none from a blur of 3 on. A wash laid crisp has that
    /// line in its pool already.
    public static func tide(pool: Double, blur: Double) -> Double {
        guard pool > 0, blur > 0.8 else { return 0 }
        return 0.9 * pool * Swift.min(Swift.max((3 - blur) / 2, 0), 1)
    }

    /// The wash as a picture's element: a layer multiplied onto what is behind it, painted directly, or, kept, an
    /// image of itself in its own space; nil for an outline with no area. The tide line lies over the softened
    /// wash and is not softened with it: a wash laid soft still dried with a fine dark line at its edge, and the
    /// softer it was laid the fainter that line.
    public var element: Picture.Element? {
        let key = seed
        var random = Threefry.Generator(key: key)
        let shift = Vector<2, Double>(
            x: random.value(in: -offset...offset),
            y: random.value(in: -offset...offset)
        )
        let base = Watercolor.Contour.sample(control, sampling: sampling, closure: .closed, step: 3).map {
            $0.translated(x: shift.x, y: shift.y)
        }
        let edge = Picture.Rough.wobbled(base, amplitude: rag, wave: 38, seed: key)
        guard let shape = Picture.Plane.Path.polygon(vertices: edge), !base.isEmpty else { return nil }
        var content: [Picture.Element] = [.fill(shape, .solid(tint.with(alpha: Float(alpha))))]
        let cx = base.reduce(0) { $0 + $1[0] } / Double(base.count)
        let cy = base.reduce(0) { $0 + $1[1] } / Double(base.count)
        let innerPoints = base.map { point in
            Picture.Plane.Point<2>([
                cx + (point[0] - cx) * 0.9 + random.value(in: -4...4),
                cy + (point[1] - cy) * 0.9 + random.value(in: -4...4),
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
        let xs = base.map { $0[0] }
        let ys = base.map { $0[1] }
        let minX = xs.min() ?? 0
        let maxX = xs.max() ?? 0
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 0
        let span = Swift.max(maxX - minX, maxY - minY)
        (0..<Int(bitPattern: blots)).forEach { _ in
            let point = Picture.Plane.Point<2>([
                random.value(in: minX...maxX),
                random.value(in: minY...maxY),
            ])
            let radius = random.value(in: 0.15...0.4) * span
            content.append(
                .falloff(
                    tint.with(alpha: Float(alpha * random.value(in: 0.2...0.5))),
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
        var whole: [Picture.Element] = [.layer(Picture.Layer(Picture(content), effects: grained))]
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
