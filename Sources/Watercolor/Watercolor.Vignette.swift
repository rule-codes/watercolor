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

    /// Renders a destination-in mask scaled by `grow` and softened by blur `soft`.
    public func mask(grow: Double = 1, soft: Double = 7) -> Picture.Element {
        let blob = Picture.Rough.blob(
            center: center,
            rx: rx * grow,
            ry: ry * grow,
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
