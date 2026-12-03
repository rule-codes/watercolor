import Geometry
public import Picture
public import Threefry

extension Watercolor {

    /// A physical sheet of watercolor paper with explicit dimensions and medium.
    public struct Paper: Sendable, Hashable {
        public var width: Double
        public var height: Double
        public var medium: Watercolor.Medium

        public init(width: Double, height: Double, medium: Watercolor.Medium) {
            self.width = width
            self.height = height
            self.medium = medium
        }
    }
}

extension Watercolor.Paper {

    /// The seed of the paper's grain: the same for every sheet, so that the grain holds still across cuts.
    public static let grain = Threefry.Key(seed: 12)

    /// The paper's tooth: grains of three sizes, each with the key its cells are drawn from, how much lighter or
    /// darker a cell is on bare paper, and how wide a cell is.
    public static let tooth: [(key: Threefry.Key, amount: Double, size: Double)] = [
        (grain.derived(99), 0.035, 1.3),
        (grain.derived(98), 0.022, 4.5),
        (grain.derived(97), 0.01, 17),
    ]

    /// How many times as strong the tooth shows in pigment as on bare paper, for each of its grains: pigment
    /// sinks into the paper's valleys and lies thin on its hills, most in the middle grain, which is the one a
    /// small picture still shows.
    public static let settling = [2.6, 3.4, 2.0]

    /// The grain of the bare paper, laid over the whole finished sheet.
    public static var bare: [Picture.Effect] {
        tooth.map { .grain(.init(seed: $0.key, amount: $0.amount, size: $0.size)) }
    }

    /// The grain of pigment: the paper's own cells again, stronger, for a layer of washes. A grain changes a
    /// pixel by its alpha, so it shows by how much pigment lies there and not at all where none does.
    public static var settled: [Picture.Effect] {
        zip(tooth, settling).map { .grain(.init(seed: $0.key, amount: $0.amount * $1, size: $0.size)) }
    }

    /// The base paper tone and warm paper-wash falloffs across the sheet.
    public func sheet() -> [Picture.Element] {
        let corners: [Picture.Plane.Point<2>] = [
            Picture.Plane.Point<2>([0, 0]),
            Picture.Plane.Point<2>([width, 0]),
            Picture.Plane.Point<2>([width, height]),
            Picture.Plane.Point<2>([0, height]),
        ]
        guard let boundary = Picture.Plane.Path.polygon(vertices: corners) else { return [] }
        let scale = width / 1080
        return [
            .fill(boundary, .solid(medium.paper)),
            .layer(
                Picture.Layer([
                    .falloff(
                        Picture.Color(hex: 0xFFFBF0, alpha: 0.55),
                        center: Picture.Plane.Point<2>([width / 2, height * 0.47]),
                        radius: 900 * scale,
                        core: 0.9
                    ),
                    .falloff(
                        Picture.Color(hex: 0xE6D6B8, alpha: 0.25),
                        center: Picture.Plane.Point<2>([width * 120 / 1080, height * 1250 / 1350]),
                        radius: 600 * scale,
                        core: 0.8
                    ),
                    .falloff(
                        Picture.Color(hex: 0xE9DCC2, alpha: 0.2),
                        center: Picture.Plane.Point<2>([width * 1000 / 1080, height * 120 / 1350]),
                        radius: 500 * scale,
                        core: 0.8
                    ),
                ])
            ),
        ]
    }

    /// A torn lower paper band beginning near `top` with a wobbled upper deckle edge.
    public func band(top: Double, seed: Threefry.Key = Threefry.Key(seed: 7)) -> Picture.Element {
        let bleed = 40.0
        let left = -bleed
        let right = width + bleed
        let bottom = height + 50
        let edge = Picture.Rough.wobbled(
            Picture.Plane.Polyline.subdivided(
                [Picture.Plane.Point<2>([left, top]), Picture.Plane.Point<2>([right, top])],
                closure: .open,
                step: 6
            ),
            amplitude: 14,
            wave: 90,
            seed: seed
        )
        let vertices = edge + [Picture.Plane.Point<2>([right, bottom]), Picture.Plane.Point<2>([left, bottom])]
        guard let shape = Picture.Plane.Path.polygon(vertices: vertices) else {
            return .layer(Picture.Layer([]))
        }
        return .layer(
            Picture.Layer(
                Picture(
                    sheet() + [
                        .layer(
                            Picture.Layer(
                                [.fill(shape, .solid(.white))],
                                effects: [.blur(.init(deviation: 12))],
                                operator: .destinationIn
                            )
                        )
                    ]
                )
            )
        )
    }
}
