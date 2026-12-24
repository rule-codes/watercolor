public import Picture
public import Threefry

extension Watercolor {

    public struct Vignette: Sendable, Hashable {
        public var center: Picture.Plane.Point<2>
        public var rx: Double
        public var ry: Double
        public var seed: Threefry.Key

        public init(center: Picture.Plane.Point<2>, rx: Double, ry: Double, seed: Threefry.Key) {
            self.center = center
            self.rx = rx
            self.ry = ry
            self.seed = seed
        }
    }
}

extension Watercolor.Vignette {

    public func mask(grow: Double = 1, soft: Double = 7, inset: Double = 0) -> Picture.Element {
        let blob = Picture.Rough.blob(
            center: center,
            rx: Swift.max(rx * grow - inset, 0),
            ry: Swift.max(ry * grow - inset, 0),
            rough: 0.2,
            seed: seed,
            count: 18
        )
        let points = Picture.Plane.Polyline.spline(blob, closure: .closed, step: 4)
        let firstSeed = seed.derived(1)
        let secondSeed = seed.derived(2)
        let ragged = Picture.Rough.wobbled(
            Picture.Rough.wobbled(points, amplitude: 26, wave: 70, seed: firstSeed),
            amplitude: 7,
            wave: 14,
            seed: secondSeed
        )
        guard let shape = Picture.Plane.Path.polygon(vertices: ragged) else {
            return .layer(Picture.Layer([]))
        }
        return .layer(
            Picture.Layer(
                [.fill(shape, .solid(.white))],
                effects: [
                    .blur(.init(deviation: soft)),
                    .displacement(.init(seed: seed, frequency: 0.045, amplitude: 7)),
                ],
                operator: .destinationIn
            )
        )
    }
}

extension Watercolor.Vignette {

    public static let edge = 3.0

    public static let tide: [(reach: Double, soft: Double, share: Double)] = [(11, 5, 0.4), (3.2, 1.3, 0.75)]

    public func boundary(grow: Double = 1, soft: Double = Self.edge) -> Picture {
        guard case .layer(var whole) = mask(grow: grow, soft: soft) else { return Picture([]) }
        whole.operator = .sourceOver
        return Picture(
            Self.tide.compactMap { band in
                guard case .layer(var within) = mask(grow: grow, soft: band.soft, inset: band.reach) else { return nil }
                within.operator = .destinationOut
                return .layer(Picture.Layer([.layer(whole), .layer(within)], opacity: Float(band.share)))
            }
        )
    }
}
