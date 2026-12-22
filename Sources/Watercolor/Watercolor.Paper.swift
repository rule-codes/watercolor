import Geometry
public import Picture
public import Threefry

extension Watercolor {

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

    public static let grain = Threefry.Key(seed: 12)

    public static let tooth: [(key: Threefry.Key, amount: Double, size: Double)] = [
        (grain.derived(99), 0.035, 1.3),
        (grain.derived(98), 0.022, 4.5),
        (grain.derived(97), 0.01, 17),
    ]

    public static let settling = [2.6, 3.4, 2.0]

    public static var bare: [Picture.Effect] {
        tooth.map { .grain(.init(seed: $0.key, amount: $0.amount, size: $0.size)) }
    }

    public static var settled: [Picture.Effect] {
        zip(tooth, settling).map { .grain(.init(seed: $0.key, amount: $0.amount * $1, size: $0.size)) }
    }

    public func sheet() -> [Picture.Element] {
        laid(room: 0)
    }

    func laid(room: Int) -> [Picture.Element] {
        let corners: [Picture.Plane.Point<2>] = [
            Picture.Plane.Point<2>([0, 0]),
            Picture.Plane.Point<2>([width, 0]),
            Picture.Plane.Point<2>([width, height]),
            Picture.Plane.Point<2>([0, height]),
        ]
        guard let boundary = Picture.Plane.Path.polygon(vertices: corners) else { return [] }
        let scale = width / 1080
        var laid: [Picture.Element] = []
        laid.reserveCapacity(2 + room)
        laid.append(.fill(boundary, .solid(medium.paper)))
        laid.append(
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
            )
        )
        return laid
    }

    public func band(top: Double, seed: Threefry.Key = Threefry.Key(seed: 7)) -> Picture.Element {
        let bleed = 40.0
        let left = -bleed
        let right = width + bleed
        let bottom = height + 50
        var vertices = Picture.Rough.wobbled(
            Picture.Plane.Polyline.subdivided(
                [Picture.Plane.Point<2>([left, top]), Picture.Plane.Point<2>([right, top])],
                closure: .open,
                step: 6
            ),
            amplitude: 14,
            wave: 90,
            seed: seed
        )
        vertices.append(Picture.Plane.Point<2>([right, bottom]))
        vertices.append(Picture.Plane.Point<2>([left, bottom]))
        guard let shape = Picture.Plane.Path.polygon(vertices: vertices) else {
            return .layer(Picture.Layer([]))
        }
        var laid = laid(room: 1)
        laid.append(
            .layer(
                Picture.Layer(
                    [.fill(shape, .solid(.white))],
                    effects: [.blur(.init(deviation: 12))],
                    operator: .destinationIn
                )
            )
        )
        return .layer(Picture.Layer(Picture(laid)))
    }
}
