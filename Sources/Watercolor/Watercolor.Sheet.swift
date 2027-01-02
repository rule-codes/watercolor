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

    public struct Sheet {
        public var back: [Picture.Element] = []
        public var lifts: [Picture.Element] = []
        public var reserves: [Picture.Element] = []
        public var front: [Picture.Element] = []
        public var lights: [Picture.Element] = []
        public var glows: [Picture.Element] = []
        public var ink: [Picture.Element] = []
        public var faint: [Picture.Element] = []
        public var lasting: (ink: [Picture.Element], faint: [Picture.Element]) = ([], [])
        public var cuts: [Picture.Element] = []
        public var seed: Threefry.Key
        public var chance: Threefry.Generator
        public var pen = Pen()
        public var texture = 1.0
        public var paper: Paper
        public var kept: Double?
        public var nodes: Watercolor.Nodes
        var trace: Watercolor.Trace?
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

    public var medium: Watercolor.Medium { paper.medium }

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

    package func keeping(_ points: [Picture.Plane.Point<2>]) -> Double? {
        guard let kept, let first = points.first else { return kept }
        var (low, high) = (SIMD2(first[0], first[1]), SIMD2(first[0], first[1]))
        for point in points {
            low = SIMD2(Swift.min(low.x, point[0]), Swift.min(low.y, point[1]))
            high = SIMD2(Swift.max(high.x, point[0]), Swift.max(high.y, point[1]))
        }
        return Self.keeping(high - low, at: kept, on: paper)
    }

    static func keeping(_ size: SIMD2<Double>, at kept: Double?, on paper: Watercolor.Paper) -> Double? {
        guard let kept, size.x * size.y * kept * kept <= largest * paper.width * paper.height else { return nil }
        return kept
    }

    static let largest = 1.5

    public static func rung(_ camera: Picture.Transform) -> Double {
        rung(stretch(camera))
    }

    static func rung(_ scale: Double) -> Double {
        guard scale > 0x1p-20, scale < 0x1p20 else { return 1 }
        let step = 1.2599210498948732
        var rung = 1.0
        while rung < scale { rung *= step }
        while rung / step >= scale { rung /= step }
        return rung
    }

    static func stretch(_ transform: Picture.Transform) -> Double {
        (transform[0, 0] * transform[1, 1] - transform[0, 1] * transform[1, 0]).magnitude.squareRoot()
    }

    public mutating func band(
        _ control: [Picture.Plane.Point<2>],
        width: Double,
        _ tint: Picture.Color,
        _ alpha: Double,
        on plane: Watercolor.Plane = .back,
        taper: Taper = .tapered
    ) {
        let points = Picture.Plane.Polyline.spline(control, closure: .open, step: 3)
        let outline = Picture.Plane.Polyline.ribbon(points) { along, total in
            let clamped = Swift.min(Swift.max(along / Swift.max(total, 1), 0.05), 0.95)
            return width / 2 * (taper == .tapered ? (0.55 + 0.45 * Double.sin(Double.pi * clamped)) : 1)
        }
        wash(outline, tint, alpha, on: plane, offset: 1.5, rag: 1.4, sampling: .linear, blots: 1)
    }

    public mutating func lift(_ center: Picture.Plane.Point<2>, radius: Double, strength: Double, core: Double = 0.45) {
        lifts.append(.falloff(Picture.Color.white.with(alpha: Float(strength)), center: center, radius: radius, core: core))
    }

    public mutating func lift(
        shape control: [Picture.Plane.Point<2>],
        strength: Double,
        sampling: Watercolor.Contour.Sampling = .linear
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.spline(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        reserves.append(.layer(Picture.Layer([.fill(shape, .solid(.white))], effects: [.blur(.init(deviation: 2))], opacity: Float(strength))))
    }

    public mutating func occlude(
        _ control: [Picture.Plane.Point<2>],
        sampling: Watercolor.Contour.Sampling = .linear
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.spline(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        let cut = Picture.Element.layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationOut))
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
        reserves.append(cut)
    }

    public mutating func cutout(
        _ control: [Picture.Plane.Point<2>],
        sampling: Watercolor.Contour.Sampling = .smooth
    ) {
        let points = sampling == .smooth ? Picture.Plane.Polyline.spline(control, closure: .closed) : control
        guard let shape = Picture.Plane.Path.polygon(vertices: points) else { return }
        cuts.append(.fill(shape, .solid(.white)))
        let cut = Picture.Element.layer(Picture.Layer([.fill(shape, .solid(.white))], operator: .destinationOut))
        back.append(cut)
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
    }

    public mutating func cutout(
        all outlines: [[Picture.Plane.Point<2>]],
        strength: Double = 1,
        sampling: Watercolor.Contour.Sampling = .smooth
    ) {
        let share = Swift.min(1, strength)
        guard share > 0 else { return }
        let fills: [Picture.Element] = outlines.compactMap { control in
            let points = sampling == .smooth ? Picture.Plane.Polyline.spline(control, closure: .closed) : control
            return Picture.Plane.Path.polygon(vertices: points).map { .fill($0, .solid(.white)) }
        }
        guard !fills.isEmpty else { return }
        cuts.append(.layer(Picture.Layer(Picture(fills), opacity: Float(share))))
        let cut = Picture.Element.layer(Picture.Layer(Picture(fills), opacity: Float(share), operator: .destinationOut))
        back.append(cut)
        front.append(cut)
        ink.append(cut)
        faint.append(cut)
        lights.append(cut)
    }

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

    public mutating func light(_ center: Picture.Plane.Point<2>, _ tint: Picture.Color, radius: Double, core: Double) {
        lights.append(.falloff(tint, center: center, radius: radius, core: core))
    }

    public mutating func shine(_ center: Picture.Plane.Point<2>, _ tint: Picture.Color, radius: Double, core: Double) {
        glows.append(.falloff(tint, center: center, radius: radius, core: core))
    }

    public mutating func lit(_ control: [Picture.Plane.Point<2>], _ tint: Picture.Color, blur: Double = 0) {
        guard let shape = Picture.Plane.Path.polygon(vertices: control) else { return }
        let fill = Picture.Element.fill(shape, .solid(tint))
        lights.append(blur > 0 ? .layer(Picture.Layer([fill], effects: [.blur(.init(deviation: blur))])) : fill)
    }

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

    mutating func drawn(_ length: Double) -> Double {
        let start = pen.at
        let shown = pen.drawn(length)
        if let trace, pen.clock != nil {
            trace.pen.append(Watercolor.Pen.Asked(start: start, span: pen.span(length), answer: shown))
        }
        return shown
    }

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
        if var open = run, open.start &+ open.ids.count == list.count {
            open.ids.append(id)
            open.box = SIMD4(Swift.min(open.box.x, piece.box.x), Swift.min(open.box.y, piece.box.y), Swift.max(open.box.z, piece.box.z), Swift.max(open.box.w, piece.box.w))
            open.last = piece.element
            run = open
        } else {
            Self.close(&run, in: &list, kept: kept, on: paper, nodes)
            run = Run(start: list.count, ids: [id], box: piece.box, first: piece.element, last: piece.element)
        }
        list.append(piece.element)
    }

    static func close(_ run: inout Run?, in list: inout [Picture.Element], kept: Double?, on paper: Watercolor.Paper, _ nodes: Watercolor.Nodes) {
        guard let open = run else { return }
        run = nil
        let held = list.dropFirst(Swift.max(0, open.start)).prefix(open.ids.count)
        guard let kept = keeping(SIMD2(open.box.z - open.box.x, open.box.w - open.box.y), at: kept, on: paper), open.ids.count > 1, held.count == open.ids.count,
            held.first == open.first, held.last == open.last,
            open.box.z > open.box.x, open.box.w > open.box.y
        else { return }
        let image = nodes.runs.value(for: Watercolor.Nodes.Run(ids: open.ids, kept: kept)) {
            let pad = 2 / kept
            let rectangle = Picture.Plane.Rectangle(
                llx: .quantized(open.box.x - pad),
                lly: .quantized(open.box.y - pad),
                urx: .quantized(open.box.z + pad),
                ury: .quantized(open.box.w + pad)
            )
            return Picture.Element.image(Picture(Array(held)), in: rectangle, scale: kept)
        }.value
        list.replaceSubrange(held.indices, with: [image])
    }

    public mutating func settle() {
        Self.close(&runs.ink, in: &ink, kept: kept, on: paper, nodes)
        Self.close(&runs.faint, in: &faint, kept: kept, on: paper, nodes)
    }

    public mutating func hatch(
        _ start: Picture.Plane.Point<2>,
        _ end: Picture.Plane.Point<2>,
        count: Cardinal,
        spread: Vector<2, Double>,
        length: Double,
        angle: Double,
        width: Double = 1.3
    ) {
        let total = Int(clamping: count)
        guard total > 0 else { return }
        let span = Vector<2, Double>(x: end[0] - start[0], y: end[1] - start[1])
        let direction = Vector<2, Double>(x: Double.cos(angle), y: Double.sin(angle))
        for index in (0..<total) {
            let fraction = total == 1 ? 0.5 : Double(index) / Double(total - 1)
            let jitter = Vector<2, Double>(
                x: chance.value(between: -spread.x, and: spread.x),
                y: chance.value(between: -spread.y, and: spread.y)
            )
            let offset = span.scaled(by: fraction) + jitter
            let origin = start.translated(x: offset.x, y: offset.y)
            let reach = direction.scaled(by: length * chance.value(between: 0.7, and: 1.2))
            let tip = origin.translated(x: reach.x, y: reach.y)
            line([origin, tip], width: width, gaps: 0, weight: .faint, alpha: 0.7)
        }
    }

    public mutating func isolated(_ body: (inout Self) -> Void) {
        let held = (seed, chance, pen)
        body(&self)
        (seed, chance, pen) = held
    }

    public mutating func plane(
        _ camera: Picture.Transform,
        wet: Watercolor.Wet? = nil,
        texture: Double = 1,
        lasting: Double? = nil,
        _ body: (inout Self) -> Void
    ) {
        settle()
        let marks = Watercolor.Nodes.Marks(self)
        if let first = wet?.drops.lazy.compactMap({ $0.start }).min() {
            pen.at = Swift.min(pen.at, first)
        }
        let held = (self.texture, self.kept)
        self.texture = texture
        self.kept = Self.rung(camera)
        body(&self)
        settle()
        (self.texture, self.kept) = held
        let shown = lasting ?? 1
        back = Self.held(back, from: marks.back, camera, wet, shown: shown)
        front = Self.held(front, from: marks.front, camera, wet, shown: shown)
        glows = Self.held(glows, from: marks.glows, camera, wet, tone: .light, shown: shown)
        lifts = Self.held(lifts, from: marks.lifts, camera, wet?.behind(by: Self.behind), tone: .light, shown: shown)
        lights = Self.held(lights, from: marks.lights, camera, wet, tone: .light, shown: shown)
        reserves = Self.held(reserves, from: marks.reserves, camera, wet, tone: .light, shown: shown)
        ink = Self.held(ink, from: marks.ink, camera, wet, tone: .light, shown: shown)
        faint = Self.held(faint, from: marks.faint, camera, wet, tone: .light, shown: shown)
        if lasting != nil {
            self.lasting.ink += ink.dropFirst(marks.ink)
            self.lasting.faint += faint.dropFirst(marks.faint)
            Self.trim(&ink, to: marks.ink)
            Self.trim(&faint, to: marks.faint)
        }
        let fresh = Array(cuts.dropFirst(marks.cuts))
        guard !fresh.isEmpty else { return }
        Self.trim(&cuts, to: marks.cuts)
        let covered = wet.map { $0.soaked(fresh, tone: .light) } ?? fresh
        guard !covered.isEmpty, shown > 0 else { return }
        let group = Picture.Group(Picture(covered), transform: camera)
        let cut = Picture.Element.layer(Picture.Layer(Picture([.group(group)]), opacity: Float(Swift.min(shown, 1)), operator: .destinationOut))
        Self.insert(cut, into: &back, at: marks.back)
        Self.insert(cut, into: &front, at: marks.front)
        Self.insert(cut, into: &ink, at: marks.ink)
        Self.insert(cut, into: &faint, at: marks.faint)
        Self.insert(cut, into: &lights, at: marks.lights)
    }

    static func insert(_ element: Picture.Element, into list: inout [Picture.Element], at mark: Int) {
        list.insert(element, at: Swift.max(0, Swift.min(mark, list.count)))
    }

    static func trim(_ list: inout [Picture.Element], to count: Int) {
        while list.count > count { _ = list.popLast() }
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
        var held: [Picture.Element] = []
        held.reserveCapacity(mark + 1)
        held += list[..<mark]
        held.append(strength < 1 ? .layer(Picture.Layer(Picture([group]), opacity: Float(strength))) : group)
        return held
    }
}

extension Watercolor.Sheet {

    public func ask(_ question: some Watercolor.Question) {
        trace?.note(question)
    }

    public var asking: Watercolor.Trace? { trace }

    public mutating func paint(inner painting: some Watercolor.Painting) {
        if let reusable = painting as? any (Watercolor.Painting & Hashable) {
            reuse(reusable)
        } else {
            painting.paint(on: &self)
        }
    }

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
        if let fragment = made(painting), fragment.pen.clock == clock { nodes.paintings.keep(fragment, for: key) }
    }

    mutating func made(_ painting: some Watercolor.Painting) -> Watercolor.Nodes.Fragment? {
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
