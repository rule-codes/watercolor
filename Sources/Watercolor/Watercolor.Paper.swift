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
