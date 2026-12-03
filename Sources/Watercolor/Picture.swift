import Cache
public import Picture
import Threefry

extension Picture {

    /// Composites a watercolor `sheet` over its paper under `vignette`, optional `placed` transform, and `over` elements.
    ///
    /// With `paper` false the painting is composited over nothing: the picture is transparent where the paint is,
    /// for a painting shown on a ground of its viewer's own, as a mark is on a page. Its washes then keep their own
    /// colour, where on paper they darken the paper's.
    public init(
        _ sheet: Watercolor.Sheet,
        vignette: Watercolor.Vignette,
        ink shown: Double = 1,
        placed: Picture.Transform? = nil,
        over: [Picture.Element] = [],
        paper laid: Bool = true
    ) {
        var sheet = sheet
        sheet.settle()
        let nodes = sheet.nodes
        let paper = sheet.paper
        /// A vignette mask: an image of it, made once.
        func mask(grow: Double = 1, soft: Double = 7) -> Picture.Element {
            nodes.sheets.value(for: .mask(Watercolor.Vignette.Mask(vignette: vignette, grow: grow, soft: soft, paper: paper))) {
                guard case .layer(var layer) = vignette.mask(grow: grow, soft: soft) else { return vignette.mask(grow: grow, soft: soft) }
                layer.operator = .sourceOver
                let (across, down) = (paper.width / 4, paper.height / 4)
                let rectangle = Picture.Plane.Rectangle(llx: .init(-across), lly: .init(-down), urx: .init(paper.width + across), ury: .init(paper.height + down))
                return .layer(Picture.Layer([.image(Picture([.layer(layer)]), in: rectangle, scale: 1)], operator: .destinationIn))
            }.value
        }
        var painting: [Picture.Element] = []

        var back = sheet.back
        let lifted = sheet.reserves + sheet.lifts
        if !lifted.isEmpty {
            back.append(.layer(Picture.Layer(Picture(lifted), operator: .destinationOut)))
        }
        back.append(mask())
        painting.append(.layer(Picture.Layer(Picture(back), blend: .multiply)))

        var glows = sheet.glows
        glows.append(mask())
        painting.append(.layer(Picture.Layer(Picture(glows), opacity: Float(shown))))

        var front = sheet.front
        front.append(mask(grow: 1.1, soft: 8))
        painting.append(.layer(Picture.Layer(Picture(front), blend: .multiply)))

        var lights = sheet.lights
        lights.append(mask(grow: 1, soft: 6))
        painting.append(
            .layer(Picture.Layer(Picture(lights), effects: [.blur(.init(deviation: 0.7))], opacity: Float(shown)))
        )

        if shown > 0 {
            var soft = sheet.faint
            soft.append(mask(grow: 1.0, soft: 6))
            painting.append(
                .layer(
                    Picture.Layer(
                        Picture(soft),
                        effects: [.blur(.init(deviation: 0.55))],
                        opacity: Float(0.75 * shown),
                        blend: .multiply
                    )
                )
            )

            var ink = sheet.ink
            ink.append(mask(grow: 1.0, soft: 6))
            let inkGrainSeed = vignette.seed.derived(5)
            painting.append(
                .layer(
                    Picture.Layer(
                        Picture(ink),
                        effects: [
                            .blur(.init(deviation: 0.35)),
                            .grain(.init(seed: inkGrainSeed, amount: 0.25, size: 1.2)),
                        ],
                        opacity: Float(shown),
                        blend: .multiply
                    )
                )
            )
        }

        // The ink of the planes that last, each at its own strength.
        if !sheet.lasting.faint.isEmpty {
            painting.append(
                .layer(Picture.Layer(Picture(sheet.lasting.faint + [mask(grow: 1.0, soft: 6)]), effects: [.blur(.init(deviation: 0.55))], opacity: 0.75, blend: .multiply))
            )
        }
        if !sheet.lasting.ink.isEmpty {
            painting.append(
                .layer(
                    Picture.Layer(
                        Picture(sheet.lasting.ink + [mask(grow: 1.0, soft: 6)]),
                        effects: [
                            .blur(.init(deviation: 0.35)),
                            .grain(.init(seed: vignette.seed.derived(5), amount: 0.25, size: 1.2)),
                        ],
                        blend: .multiply
                    )
                )
            )
        }

        let page = nodes.sheets.value(for: .paper(paper)) {
            let rectangle = Picture.Plane.Rectangle(llx: .init(0), lly: .init(0), urx: .init(paper.width), ury: .init(paper.height))
            return .image(Picture(paper.sheet()), in: rectangle, scale: 1)
        }.value
        var elements = laid ? [page] : []
        if let placed {
            elements.append(.group(Picture.Group(Picture(painting), transform: placed)))
        } else {
            elements += painting
        }
        elements += over

        self = [
            .layer(
                Picture.Layer(
                    Picture(elements),
                    effects: [
                        .grain(.init(seed: Watercolor.Paper.grain.derived(99), amount: 0.035, size: 1.3)),
                        .grain(.init(seed: Watercolor.Paper.grain.derived(98), amount: 0.022, size: 4.5)),
                        .grain(.init(seed: Watercolor.Paper.grain.derived(97), amount: 0.01, size: 17)),
                    ]
                )
            )
        ]
    }
}
