import Cache
public import Picture
import Threefry

extension Picture {

    /// Composites a watercolor `sheet` over its paper under `vignette`, optional `placed` transform, and `over` elements.
    ///
    /// With `paper` `.omitted` the painting is composited over nothing: the picture is transparent where the paint is,
    /// for a painting shown on a ground of its viewer's own, as a mark is on a page. Its washes then keep their own
    /// colour, where on paper they darken the paper's. The washes of the back plane are cut at the vignette's
    /// edge, their pigment settled in the paper's grain, and once more along the inside of that edge, where they
    /// pooled and dried darker. The ink of the planes that last is laid each at its own strength.
    public init(
        _ sheet: Watercolor.Sheet,
        vignette: Watercolor.Vignette,
        ink shown: Double = 1,
        placed: Picture.Transform? = nil,
        over: [Picture.Element] = [],
        paper laying: Watercolor.Paper.Laying = .laid
    ) {
        var sheet = sheet
        sheet.settle()
        let nodes = sheet.nodes
        let paper = sheet.paper
        /// A sheet-sized image of what a vignette leaves, made once, to cut a layer down to.
        func kept(_ key: Watercolor.Vignette.Mask, _ make: () -> Picture) -> Picture.Element {
            nodes.sheets.value(for: .mask(key)) {
                let (across, down) = (paper.width / 4, paper.height / 4)
                let rectangle = Picture.Plane.Rectangle(llx: .quantized(-across), lly: .quantized(-down), urx: .quantized(paper.width + across), ury: .quantized(paper.height + down))
                return .layer(Picture.Layer([.image(make(), in: rectangle, scale: 1)], operator: .destinationIn))
            }.value
        }
        /// A vignette mask.
        func mask(grow: Double = 1, soft: Double = 7) -> Picture.Element {
            kept(Watercolor.Vignette.Mask(vignette: vignette, grow: grow, soft: soft, paper: paper)) {
                guard case .layer(var layer) = vignette.mask(grow: grow, soft: soft) else { return Picture([]) }
                layer.operator = .sourceOver
                return Picture([.layer(layer)])
            }
        }
        /// The rim of the vignette, where the washes it cuts pooled.
        func rim() -> Picture.Element {
            kept(Watercolor.Vignette.Mask(vignette: vignette, grow: 1, soft: Watercolor.Vignette.edge, paper: paper, rim: true)) { vignette.rim() }
        }
        var painting: [Picture.Element] = []

        var back = sheet.back
        let lifted = sheet.reserves + sheet.lifts
        if !lifted.isEmpty {
            back.append(.layer(Picture.Layer(Picture(lifted), operator: .destinationOut)))
        }
        painting.append(.layer(Picture.Layer(Picture(back + [mask(soft: Watercolor.Vignette.edge)]), effects: Watercolor.Paper.settled, blend: .multiply)))
        if !sheet.back.isEmpty {
            painting.append(.layer(Picture.Layer(Picture(back + [rim()]), blend: .multiply)))
        }

        var glows = sheet.glows
        glows.append(mask())
        painting.append(.layer(Picture.Layer(Picture(glows), opacity: Float(shown))))

        var front = sheet.front
        front.append(mask(grow: 1.1, soft: 8))
        painting.append(.layer(Picture.Layer(Picture(front), effects: Watercolor.Paper.settled, blend: .multiply)))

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
            let rectangle = Picture.Plane.Rectangle(llx: .quantized(0), lly: .quantized(0), urx: .quantized(paper.width), ury: .quantized(paper.height))
            return .image(Picture(paper.sheet()), in: rectangle, scale: 1)
        }.value
        var elements = laying == .laid ? [page] : []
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
                    effects: Watercolor.Paper.bare
                )
            )
        ]
    }
}

extension Picture {

    @available(*, deprecated, message: "rewrite: Picture($0, vignette: $1, ink: $2, placed: $3, over: $4, paper: ($5) ? .laid : .omitted)")
    public init(
        _ sheet: Watercolor.Sheet,
        vignette: Watercolor.Vignette,
        ink shown: Double = 1,
        placed: Picture.Transform? = nil,
        over: [Picture.Element] = [],
        paper laid: Bool
    ) {
        self.init(sheet, vignette: vignette, ink: shown, placed: placed, over: over, paper: laid ? .laid : .omitted)
    }
}
