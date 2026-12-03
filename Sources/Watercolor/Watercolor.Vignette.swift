public import Picture
public import Threefry

extension Watercolor {

    /// A soft, ragged watercolor vignette mask centered on the sheet.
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

    /// Renders a destination-in mask scaled by `grow`, drawn in by `inset` all round, and softened by blur `soft`.
    public func mask(grow: Double = 1, soft: Double = 7, inset: Double = 0) -> Picture.Element {
        let blob = Picture.Rough.blob(
            center: center,
            rx: Swift.max(rx * grow - inset, 0),
            ry: Swift.max(ry * grow - inset, 0),
            rough: 0.2,
            seed: seed,
            count: 18
        )
        let points = Picture.Plane.Polyline.catmullRom(blob, closure: .closed, step: 4)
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

    /// How soft the edge is that the vignette cuts a painting's washes at: that of a wash that dried, not of a
    /// spray.
    public static let edge = 3.0

    /// The bands along the inside of the edge where a wash pooled as it dried: how far each reaches in, how soft
    /// its inner side is, and its share of the pigment that lies there once more. A wide faint band and a fine
    /// strong line at the very edge.
    public static let tide: [(reach: Double, soft: Double, share: Double)] = [(11, 5, 0.4), (3.2, 1.3, 0.75)]

    /// The rim of the vignette as a picture: opaque where a wash that fills the vignette pooled at its edge and
    /// dried darker, clear everywhere else. It lies wholly within `mask(grow:soft:)`.
    public func rim(grow: Double = 1, soft: Double = Self.edge) -> Picture {
        Picture(
            Self.tide.compactMap { band in
                guard case .layer(var whole) = mask(grow: grow, soft: soft),
                    case .layer(var within) = mask(grow: grow, soft: band.soft, inset: band.reach)
                else { return nil }
                whole.operator = .sourceOver
                within.operator = .destinationOut
                return .layer(Picture.Layer([.layer(whole), .layer(within)], opacity: Float(band.share)))
            }
        )
    }
}
