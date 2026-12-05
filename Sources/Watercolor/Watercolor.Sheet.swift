import Cache
public import Cardinal
import Easing
public import Geometry
import Hash
import Noise
import Numeric
public import Picture
public import Rational
public import Threefry
public import Vector

extension Watercolor {

    /// An accumulating watercolor canvas holding wash, lift, glow, light, and ink passes.
    public struct Sheet {
        public var back: [Picture.Element] = []
        /// Light on the back plane: pigment lifted around what shines, which nothing in front takes back.
        public var lifts: [Picture.Element] = []
        /// Paper kept white on the back plane under what is painted over it, taken back where that is hidden.
        public var reserves: [Picture.Element] = []
        public var front: [Picture.Element] = []
        public var lights: [Picture.Element] = []
        public var glows: [Picture.Element] = []
        public var ink: [Picture.Element] = []
        public var faint: [Picture.Element] = []
        /// The ink of the planes that last: it shows at the strength its plane gave it, whatever the ink of the
        /// rest of the sheet shows at.
        public var lasting: (ink: [Picture.Element], faint: [Picture.Element]) = ([], [])
        public var cuts: [Picture.Element] = []
        public var seed: Threefry.Key
        public var chance: Threefry.Generator
        public var pen = Pen()
        public var texture = 1.0
        public var paper: Paper
        /// The pixels to a unit a wash is kept at, inside a plane, where washes and runs of lines
        /// are handed over as images of themselves, drawn once in the plane's own space, so that a camera that moves
        /// over a settled painting moves a kept image; nil where it is painted directly.
        public var kept: Double?
        /// Where what was painted before is found again by what it was painted from.
        public var nodes: Watercolor.Nodes
        /// What the painting being painted has asked of the frame; nil outside a painting that may be reused.
        var trace: Watercolor.Trace?
        /// The runs of settled pieces still open at the end of the ink passes.
        var runs: (ink: Run?, faint: Run?) = (nil, nil)

        public init(seed: Threefry.Key, paper: Paper, nodes: Watercolor.Nodes = Watercolor.Nodes()) {
            self.seed = seed
            self.chance = Threefry.Generator(key: seed)
            self.paper = paper
            self.nodes = nodes
        }
    }
}

extension Watercolor.Sheet {
    public static let behind: Rational = 0.3

    /// The sheet's pigment and ink medium.
    public var medium: Watercolor.Medium { paper.medium }

    /// Advances and returns the next deterministic key for a mark on this sheet.
    public mutating func fresh() -> Threefry.Key {
        seed = seed.derived(7919)
        return seed
    }

    mutating func append(_ element: Picture.Element, on plane: Watercolor.Plane) {
        switch plane {
        case .back:
            back.append(element)

        case .front:
            front.append(element)
        }
    }

    /// Paints a watercolor wash within `control` points onto `plane`.
    public mutating func wash(
        _ control: [Picture.Plane.Point<2>],
        _ tint: Picture.Color,
        _ alpha: Double,
        on plane: Watercolor.Plane = .back,
        offset: Double = 5,
        rag: Double = 2.6,
        pool: Double = 1.0,
        blur: Double = 0.6,
        sampling: Watercolor.Contour.Sampling = .smooth,
        blots: Cardinal = 3,
        granulate: Double = 1
    ) {
        let wash = Watercolor.Wash(
            control: control,
            tint: tint,
            alpha: alpha,
            offset: offset,
            rag: rag,
            pool: pool,
            blur: blur,
            sampling: sampling,
            blots: blots,
            granulate: granulate,
            seed: fresh(),
            texture: texture,
            kept: keeping(control)
        )
        guard let element = nodes.washes.value(for: wash, make: { wash.element }).value else { return }
        append(element, on: plane)
    }

    /// The pixels to a unit what is painted within `points` is kept at: none for an image much larger than the
    /// frame, as a camera come close makes of a wide wash, which is painted directly, so that only what the frame
    /// shows of it is drawn.
    package func keeping(_ points: [Picture.Plane.Point<2>]) -> Double? {
        guard let kept, let first = points.first else { return kept }
        var (low, high) = (SIMD2(first[0], first[1]), SIMD2(first[0], first[1]))
        for point in points {
            low = pointwiseMin(low, SIMD2(point[0], point[1]))
            high = pointwiseMax(high, SIMD2(point[0], point[1]))
        }
        return Self.keeping(high - low, at: kept, on: paper)
    }

    /// The pixels to a unit what is `size` large is kept at, where its plane keeps at `kept`.
    static func keeping(_ size: SIMD2<Double>, at kept: Double?, on paper: Watercolor.Paper) -> Double? {
        guard let kept, size.x * size.y * kept * kept <= largest * paper.width * paper.height else { return nil }
        return kept
    }

    /// How many frames' worth of pixels a kept image holds at most.
    static let largest = 1.5

    /// The pixels to a unit a plane's washes are kept at under a camera: the first step of a ladder of steps a
    /// cube root of two apart that is at least the camera's own scale, so that a kept wash is read at between
    /// four fifths of its size and its whole size, and is drawn again only when the camera crosses a step.
    public static func rung(_ camera: Picture.Transform) -> Double {
        rung(stretch(camera))
    }

    /// The step of the ladder at or above a scale.
    static func rung(_ scale: Double) -> Double {
        guard scale > 0x1p-20, scale < 0x1p20 else { return 1 }
        let step = 1.2599210498948732
        var rung = 1.0
        while rung < scale { rung *= step }
        while rung / step >= scale { rung /= step }
        return rung
    }

    /// How much longer a transform makes a length, where it stretches every way alike.
    static func stretch(_ transform: Picture.Transform) -> Double {
        Swift.abs(transform[0, 0] * transform[1, 1] - transform[0, 1] * transform[1, 0]).squareRoot()
    }

    /// Paints a brushstroke band of `width` along `control`.
    public mutating func band(
        _ control: [Picture.Plane.Point<2>],
        width: Double,
        _ tint: Picture.Color,
        _ alpha: Double,
        on plane: Watercolor.Plane = .back,
        taper: Taper = .tapered
    ) {
        let points = Picture.Plane.Polyline.catmullRom(control, closure: .open, step: 3)
        let outline = Picture.Plane.Polyline.ribbon(points) { along, total in
            let clamped = Easing<Double>.clamped(along / Swift.max(total, 1), to: 0.05...0.95)
            return width / 2 * (taper == .tapered ? (0.55 + 0.45 * Double.sin(Double.pi * clamped)) : 1)
        }
        wash(outline, tint, alpha, on: plane, offset: 1.5, rag: 1.4, sampling: .linear, blots: 1)
    }

    /// Lifts back-plane pigment softly, as light does, around `center`.
    public mutating func lift(_ center: Picture.Plane.Point<2>, radius: Double, strength: Double, core: Double = 0.45) {
        lifts.append(.falloff(Picture.Color.white.with(alpha: Float(strength)), center: center, radius: radius, core: core))
    }

    /// Keeps the back plane's paper inside the closed polygon `control`, for what is painted over it.
    public mutating func lift(
        shape control: [Picture.Plane.Point<2>],
        strength: Double,
        sampling: Watercolor.Contour.Sampling = .linear
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.catmullRom(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        reserves.append(.layer(Picture.Layer([.fill(shape, .solid(.white))], effects: [.blur(.init(deviation: 2))], opacity: Float(strength))))
    }

    /// Cuts out foreground, ink, faint and light passes inside `control`, and the paper kept there before.
    public mutating func occlude(
        _ control: [Picture.Plane.Point<2>],
        sampling: Watercolor.Contour.Sampling = .linear
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.catmullRom(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        let cut = Picture.Element.layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationOut))
        settle()
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
        reserves.append(cut)
    }

    /// Cuts out all pigment and ink passes inside `control` and records the cut for plane grouping.
    public mutating func cutout(
        _ control: [Picture.Plane.Point<2>],
        sampling: Watercolor.Contour.Sampling = .smooth
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.catmullRom(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        cuts.append(.fill(shape, .solid(.white)))
        let cut = Picture.Element.layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationOut))
        settle()
        back.append(cut)
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
    }

    /// Cuts out all pigment and ink passes inside the closed polygons `outlines` taken together, by `strength`: 1
    /// leaves bare paper, less leaves that share of what was there, and where outlines overlap no more is cut than
    /// where one lies. A strength that changes over time takes what is behind away smoothly.
    public mutating func cutout(
        all outlines: [[Picture.Plane.Point<2>]],
        strength: Double = 1,
        sampling: Watercolor.Contour.Sampling = .smooth
    ) {
        let share = Swift.min(1, strength)
        guard share > 0 else { return }
        let fills: [Picture.Element] = outlines.compactMap { control in
            let points = sampling == .smooth ? Picture.Plane.Polyline.catmullRom(control, closure: .closed) : control
            return Picture.Plane.Path.polygon(vertices: points).map { .fill($0, .solid(.white)) }
        }
        guard !fills.isEmpty else { return }
        cuts.append(.layer(Picture.Layer(Picture(fills), opacity: Float(share))))
        let cut = Picture.Element.layer(Picture.Layer(Picture(fills), opacity: Float(share), operator: .destinationOut))
        settle()
        back.append(cut)
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
    }

    /// Paints a part of a figure, `size` pixels to its unit: what is under it cut away where `cut`, a wash on the
    /// front plane, and its outline in ink of `pen` width, none at 0.
    public mutating func part(
        _ outline: [Picture.Plane.Point<2>],
        _ tint: Picture.Color,
        _ alpha: Double,
        size: Double,
        pen: Double,
        under: Watercolor.Sheet.Under = .cut,
        sampling: Watercolor.Contour.Sampling = .smooth
    ) {
        if under == .cut { cutout(outline, sampling: sampling) }
        wash(outline, tint, alpha, on: .front, offset: 0.8 * size, rag: 0.8, pool: 1, blur: 0.6, sampling: sampling, blots: 1)
        if pen > 0 {
            line(outline, width: pen, closure: .closed, sampling: sampling, gaps: 0.4)
        }
    }

    /// Paints a limb along `spine`, `width` wide and tapering to its end, `size` pixels to its figure's unit, its
    /// outline in ink of `pen` width.
    public mutating func limb(
        _ spine: [Picture.Plane.Point<2>],
        width: Double,
        _ tint: Picture.Color,
        _ alpha: Double,
        size: Double,
        pen: Double
    ) {
        guard spine.count > 1 else { return }
        let outline = Picture.Plane.Polyline.ribbon(spine) { along, total in
            width / 2 * (0.85 - 0.35 * along / Swift.max(total, 1e-6))
        }
        wash(outline, tint, alpha, on: .front, offset: 0.5 * size, rag: 0.5, pool: 0.8, blur: 0.5, blots: 0)
        line(outline, width: pen, closure: .closed, gaps: 0.35)
    }

    /// Adds the medium's multi-ring warm glow at `center`.
    public mutating func glow(_ center: Picture.Plane.Point<2>, radius: Double, strength: Double = 1) {
        let shares: [(Double, Double, Double)] = [(0.42, 1, 0.35), (0.55, 0.38, 0.4), (0.85, 0.12, 0.5)]
        for (tint, share) in zip(medium.glow, shares) {
            glows.append(
                .falloff(
                    tint.with(alpha: Float(share.0 * strength)),
                    center: center,
                    radius: radius * share.1,
                    core: share.2
                )
            )
        }
    }

    /// Adds a soft highlight falloff on the lights pass.
    public mutating func light(_ center: Picture.Plane.Point<2>, _ tint: Picture.Color, radius: Double, core: Double) {
        lights.append(.falloff(tint, center: center, radius: radius, core: core))
    }

    /// Adds a warm falloff on the glows pass.
    public mutating func shine(_ center: Picture.Plane.Point<2>, _ tint: Picture.Color, radius: Double, core: Double) {
        glows.append(.falloff(tint, center: center, radius: radius, core: core))
    }

    /// Fills a lit polygon on the lights pass, optionally blurred.
    public mutating func lit(_ control: [Picture.Plane.Point<2>], _ tint: Picture.Color, blur: Double = 0) {
        guard let shape = Picture.Plane.Path.polygon(vertices: control) else { return }
        let fill = Picture.Element.fill(shape, .solid(tint))
        lights.append(blur > 0 ? .layer(Picture.Layer([fill], effects: [.blur(.init(deviation: blur))])) : fill)
    }

    /// Draws an organic pressure-varied ink line along `control`.
    public mutating func line(
        _ control: [Picture.Plane.Point<2>],
        width: Double = 2.2,
        closure: Picture.Plane.Polyline.Closure = .open,
        sampling: Watercolor.Contour.Sampling = .smooth,
        gaps: Double = 0.55,
        weight: Weight = .ink,
        alpha: Double = 0.9
    ) {
        let stroke = Watercolor.Stroke(
            control: control,
            width: width,
            closure: closure,
            sampling: sampling,
            gaps: gaps,
            weight: weight,
            alpha: alpha,
            seed: fresh(),
            ink: medium.ink,
            dot: nil
        )
        let (path, number) = nodes.path(of: stroke)
        guard path.total > 0.5 else { return }
        let shown = drawn(path.total)
        guard shown > 0 else { return }
        if shown >= 1 {
            put(nodes.pieces(of: stroke, along: path, number: number), settled: number)
        } else {
            put(stroke.pieces(along: path, shown: shown), settled: nil)
        }
    }

    /// How much of a line of `length` the pen has drawn, in `0...1`; the pen moves on to the next line, and the
    /// painting being painted is noted to have asked.
    mutating func drawn(_ length: Double) -> Double {
        let start = pen.at
        let shown = pen.drawn(length)
        if let trace, pen.clock != nil {
            trace.pen.append(Watercolor.Pen.Asked(start: start, span: pen.span(length), answer: shown))
        }
        return shown
    }

    /// Draws an organic ink dot at `center` with approximate `radius`.
    public mutating func dot(_ center: Picture.Plane.Point<2>, _ radius: Double, alpha: Double = 0.9) {
        let stroke = Watercolor.Stroke(
            control: [center],
            width: 0,
            closure: .closed,
            sampling: .smooth,
            gaps: 0,
            weight: .ink,
            alpha: alpha,
            seed: fresh(),
            ink: medium.ink,
            dot: radius
        )
        guard drawn(1) > 0 else { return }
        let (path, number) = nodes.path(of: stroke)
        put(nodes.pieces(of: stroke, along: path, number: number), settled: number)
    }

    /// Puts a stroke's pieces on their passes. Pieces of a stroke drawn whole, `settled` under its number, that
    /// follow one another on a pass of a plane are gathered into a run, kept as one image when the run
    /// ends: at a cut, at the end of a plane, and between the paintings of a group, so that a figure that moves
    /// and the scenery around it are never one run.
    mutating func put(_ pieces: [Watercolor.Stroke.Piece], settled: Int?) {
        for (place, piece) in pieces.enumerated() {
            switch piece.weight {
            case .ink: Self.put(piece, settled.map { $0 &* 64 &+ place }, on: &ink, &runs.ink, kept: kept, on: paper, nodes)
            case .faint: Self.put(piece, settled.map { $0 &* 64 &+ place }, on: &faint, &runs.faint, kept: kept, on: paper, nodes)
            }
        }
    }

    static func put(_ piece: Watercolor.Stroke.Piece, _ id: Int?, on list: inout [Picture.Element], _ run: inout Run?, kept: Double?, on paper: Watercolor.Paper, _ nodes: Watercolor.Nodes) {
        guard let id, kept != nil else {
            list.append(piece.element)
            return
        }
        if var open = run, open.start + open.ids.count == list.count {
            open.ids.append(id)
            open.box = SIMD4(Swift.min(open.box[0], piece.box[0]), Swift.min(open.box[1], piece.box[1]), Swift.max(open.box[2], piece.box[2]), Swift.max(open.box[3], piece.box[3]))
            open.last = piece.element
            run = open
        } else {
            Self.close(&run, in: &list, kept: kept, on: paper, nodes)
            run = Run(start: list.count, ids: [id], box: piece.box, first: piece.element, last: piece.element)
        }
        list.append(piece.element)
    }

    /// Ends a run of settled pieces: where they still stand as they were put, they are replaced by one image of
    /// them all, kept at the plane's pixels to a unit.
    static func close(_ run: inout Run?, in list: inout [Picture.Element], kept: Double?, on paper: Watercolor.Paper, _ nodes: Watercolor.Nodes) {
        guard let open = run else { return }
        run = nil
        let end = open.start + open.ids.count
        guard let kept = keeping(SIMD2(open.box[2] - open.box[0], open.box[3] - open.box[1]), at: kept, on: paper), open.ids.count > 1, end <= list.count, list[open.start] == open.first,
            list[end - 1] == open.last,
            open.box[2] > open.box[0], open.box[3] > open.box[1]
        else { return }
        let image = nodes.runs.value(for: Watercolor.Nodes.Run(ids: open.ids, kept: kept)) {
            let pad = 2 / kept
            let rectangle = Picture.Plane.Rectangle(
                llx: .quantized(open.box[0] - pad),
                lly: .quantized(open.box[1] - pad),
                urx: .quantized(open.box[2] + pad),
                ury: .quantized(open.box[3] + pad)
            )
            return Picture.Element.image(Picture(Array(list[open.start..<end])), in: rectangle, scale: kept)
        }.value
        list.replaceSubrange(open.start..<end, with: [image])
    }

    /// Ends the runs of settled pieces on both ink passes; whoever changes `ink` or `faint` itself calls this first.
    public mutating func settle() {
        Self.close(&runs.ink, in: &ink, kept: kept, on: paper, nodes)
        Self.close(&runs.faint, in: &faint, kept: kept, on: paper, nodes)
    }

    /// Draws `count` short faint hatch strokes between `start` and `end`.
    public mutating func hatch(
        _ start: Picture.Plane.Point<2>,
        _ end: Picture.Plane.Point<2>,
        count: Cardinal,
        spread: Vector<2, Double>,
        length: Double,
        angle: Double,
        width: Double = 1.3
    ) {
        let total = Int(bitPattern: count)
        guard total > 0 else { return }
        let span = Vector<2, Double>(x: end[0] - start[0], y: end[1] - start[1])
        let direction = Vector<2, Double>(x: Double.cos(angle), y: Double.sin(angle))
        (0..<total).forEach { index in
            let fraction = total == 1 ? 0.5 : Double(index) / Double(total - 1)
            let jitter = Vector<2, Double>(
                x: chance.value(in: -spread.x...spread.x),
                y: chance.value(in: -spread.y...spread.y)
            )
            let offset = span.scaled(by: fraction) + jitter
            let origin = start.translated(x: offset.x, y: offset.y)
            let reach = direction.scaled(by: length * chance.value(in: 0.7...1.2))
            let tip = origin.translated(x: reach.x, y: reach.y)
            line([origin, tip], width: width, gaps: 0, weight: .faint, alpha: 0.7)
        }
    }

    /// Runs `body` and restores `seed`, `chance`, and `pen` afterward.
    public mutating func isolated(_ body: (inout Self) -> Void) {
        let held = (seed, chance, pen)
        body(&self)
        (seed, chance, pen) = held
    }

    /// Groups everything drawn inside `body` under `camera`, optional `wet` bleed, and `texture` scale. Its lines
    /// show where its wet has spread and go where it has sunk, as its washes do, so that no line stands without
    /// its wash.
    ///
    /// A plane that is `lasting` is shown whole at that strength, washes and lines alike, and its lines keep it
    /// whatever the ink of the rest of the sheet shows at: what stays while the rest leaves. Its lines lie over
    /// all others, and a plane painted after it does not cut them.
    public mutating func plane(
        _ camera: Picture.Transform,
        wet: Watercolor.Wet? = nil,
        texture: Double = 1,
        lasting: Double? = nil,
        _ body: (inout Self) -> Void
    ) {
        settle()
        let marks = (back.count, front.count, glows.count, lifts.count, lights.count, ink.count, faint.count, reserves.count)
        let cutting = cuts.count
        if let first = wet?.drops.compactMap(\.start).min() {
            pen.at = Swift.min(pen.at, first)
        }
        let held = (self.texture, self.kept)
        self.texture = texture
        self.kept = Self.rung(camera)
        body(&self)
        settle()
        (self.texture, self.kept) = held
        let shown = lasting ?? 1
        back = Self.held(back, from: marks.0, camera, wet, shown: shown)
        front = Self.held(front, from: marks.1, camera, wet, shown: shown)
        glows = Self.held(glows, from: marks.2, camera, wet, tone: .light, shown: shown)
        lifts = Self.held(lifts, from: marks.3, camera, wet?.behind(by: Self.behind), tone: .light, shown: shown)
        lights = Self.held(lights, from: marks.4, camera, wet, tone: .light, shown: shown)
        reserves = Self.held(reserves, from: marks.7, camera, wet, tone: .light, shown: shown)
        ink = Self.held(ink, from: marks.5, camera, wet, tone: .light, shown: shown)
        faint = Self.held(faint, from: marks.6, camera, wet, tone: .light, shown: shown)
        if lasting != nil {
            self.lasting.ink += ink[Swift.min(marks.5, ink.count)...]
            self.lasting.faint += faint[Swift.min(marks.6, faint.count)...]
            ink.removeSubrange(Swift.min(marks.5, ink.count)...)
            faint.removeSubrange(Swift.min(marks.6, faint.count)...)
        }
        guard cuts.count > cutting else { return }
        let fresh = Array(cuts[cutting...])
        cuts.removeSubrange(cutting...)
        let covered = wet.map { $0.soaked(fresh, tone: .light) } ?? fresh
        guard !covered.isEmpty, shown > 0 else { return }
        let group = Picture.Group(Picture(covered), transform: camera)
        let cut = Picture.Element.layer(Picture.Layer(Picture([.group(group)]), opacity: Float(Swift.min(shown, 1)), operator: .destinationOut))
        back.insert(cut, at: marks.0)
        front.insert(cut, at: marks.1)
        ink.insert(cut, at: marks.5)
        faint.insert(cut, at: marks.6)
        lights.insert(cut, at: marks.4)
    }

    static func held(
        _ list: [Picture.Element],
        from mark: Int,
        _ camera: Picture.Transform,
        _ wet: Watercolor.Wet?,
        tone: Watercolor.Wet.Tone = .pigment,
        shown strength: Double = 1
    ) -> [Picture.Element] {
        guard list.count > mark else { return list }
        let fresh = Array(list[mark...])
        let shown = wet.map { $0.soaked(fresh, tone: tone) } ?? fresh
        guard !shown.isEmpty, strength > 0 else { return Array(list[..<mark]) }
        let group = Picture.Element.group(Picture.Group(Picture(shown), transform: camera))
        return Array(list[..<mark]) + [strength < 1 ? .layer(Picture.Layer(Picture([group]), opacity: Float(strength))) : group]
    }
}

extension Watercolor.Sheet {

    /// Records `question`, asked of the frame by the painting being painted, so that the painting is reused only
    /// on a frame that answers it the same.
    public func ask(_ question: some Watercolor.Question) {
        trace?.note(question)
    }

    /// Where what the painting being painted asks of the frame is recorded; nil outside a painting that may be reused.
    public var asking: Watercolor.Trace? { trace }

    /// Paints `painting`, or, where it is `Hashable` and was painted before from equal inputs, hands its marks back.
    public mutating func paint(inner painting: some Watercolor.Painting) {
        if let reusable = painting as? any (Watercolor.Painting & Hashable) {
            reuse(reusable)
        } else {
            painting.paint(on: &self)
        }
    }

    /// Paints `painting` unless this sheet's nodes hold it painted from equal inputs: the same painting on a
    /// sheet in the same state, on a frame that answers what it asked as this one does.
    public mutating func reuse<Painting: Watercolor.Painting & Hashable>(_ painting: Painting) {
        settle()
        let key = Hash.Once(
            Watercolor.Nodes.Key(
                painted: Watercolor.Nodes.Painted(painting),
                entry: Watercolor.Nodes.Entry(
                    seed: seed,
                    chance: chance,
                    at: pen.at,
                    gap: pen.gap,
                    speed: pen.speed,
                    timed: pen.clock != nil,
                    texture: texture,
                    kept: kept,
                    paper: paper
                )
            )
        )
        let clock = pen.clock
        if let found = nodes.paintings.found(key, where: { $0.holds(at: clock) }) { return take(found.value) }
        let fragment = made(painting)
        if fragment.pen.clock == clock { nodes.paintings.keep(fragment, for: key) }
    }

    /// Paints `painting` and returns what it made, with what it asked.
    mutating func made(_ painting: some Watercolor.Painting) -> Watercolor.Nodes.Fragment {
        let marks = Watercolor.Nodes.Marks(self)
        let outer = trace
        let own = Watercolor.Trace()
        trace = own
        painting.paint(on: &self)
        settle()
        trace = outer
        outer?.absorb(own.pen, own.others)
        return Watercolor.Nodes.Fragment(self, from: marks, asked: own.pen, others: own.others)
    }

    /// Hands back what a painting made before.
    mutating func take(_ fragment: Watercolor.Nodes.Fragment) {
        back += fragment.back
        lifts += fragment.lifts
        reserves += fragment.reserves
        front += fragment.front
        lights += fragment.lights
        glows += fragment.glows
        ink += fragment.ink
        faint += fragment.faint
        cuts += fragment.cuts
        seed = fragment.seed
        chance = fragment.chance
        let clock = pen.clock
        pen = fragment.pen
        pen.clock = clock
        trace?.absorb(fragment.asked, fragment.others)
    }
}
