import Cardinal
import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Watercolor.Sheet Tests` {
    static let square = [[20.0, 20], [60, 20], [60, 60], [20, 60]].map { Picture.Plane.Point<2>($0) }
    static let round = Picture.Plane.Polyline.spline(square, closure: .closed)

    static func white(_ outline: [Picture.Plane.Point<2>]) -> Picture.Element? {
        Picture.Plane.Path.polygon(vertices: outline).map { Picture.Element.fill($0, .solid(.white)) }
    }

    static func painted(_ paint: (inout Watercolor.Sheet) -> Void) -> Watercolor.Sheet {
        var sheet = `Painting Tests`.sheet
        paint(&sheet)
        return sheet
    }

    static func empty(_ sheet: Watercolor.Sheet) -> Bool {
        `Watercolor.Sheet Tests`.lists.allSatisfy { sheet[keyPath: $0].isEmpty }
    }

    @Test
    func `an outline is taken as it is or smoothed, as it was asked`() throws {
        let straight = Picture.Layer([try #require(Self.white(Self.square))], operator: .destinationOut)
        let smooth = Picture.Layer([try #require(Self.white(Self.round))], operator: .destinationOut)
        #expect(Self.painted { $0.occlude(Self.square) }.front == [.layer(straight)])
        #expect(Self.painted { $0.occlude(Self.square, sampling: .smooth) }.front == [.layer(smooth)])
        #expect(Self.painted { $0.cutout(Self.square, sampling: .linear) }.back == [.layer(straight)])
        #expect(Self.painted { $0.cutout(Self.square) }.back == [.layer(smooth)])
        #expect(Self.painted { $0.cutout(all: [Self.square], sampling: .linear) }.back == [.layer(straight)])
        #expect(Self.painted { $0.cutout(all: [Self.square]) }.back == [.layer(smooth)])
        let lifted = { (outline: [Picture.Plane.Point<2>]) in
            Picture.Element.layer(Picture.Layer([Self.white(outline)!], effects: [.blur(.init(deviation: 2))], opacity: 0.5))
        }
        #expect(Self.painted { $0.lift(shape: Self.square, strength: 0.5) }.reserves == [lifted(Self.square)])
        #expect(Self.painted { $0.lift(shape: Self.square, strength: 0.5, sampling: .smooth) }.reserves == [lifted(Self.round)])
    }

    @Test
    func `an outline of two points holds no area and leaves the sheet as it was`() {
        let line = Array(Self.square.prefix(2))
        #expect(Self.empty(Self.painted { $0.lift(shape: line, strength: 1) }))
        #expect(Self.empty(Self.painted { $0.occlude(line) }))
        #expect(Self.empty(Self.painted { $0.cutout(line, sampling: .linear) }))
        #expect(Self.empty(Self.painted { $0.cutout(all: [line], sampling: .linear) }))
        #expect(Self.empty(Self.painted { $0.lit(line, .white) }))
        #expect(Self.empty(Self.painted { $0.wash([], .black, 1) }))
    }

    @Test
    func `hatching draws as many lines as it is asked, and a single one half way`() {
        func hatched(_ count: Cardinal) -> Watercolor.Sheet {
            Self.painted { $0.hatch(Self.square[0], Self.square[1], count: count, spread: .zero, length: 20, angle: 1) }
        }
        #expect(Self.empty(hatched(0)))
        #expect(hatched(1).faint.count == 1)
        #expect(hatched(4).faint.count == 4)
        var middle = `Painting Tests`.sheet
        middle.hatch(Self.square[0].translated(x: 20, y: 0), Self.square[1].translated(x: 20, y: 0), count: 2, spread: .zero, length: 20, angle: 1)
        #expect(hatched(1).faint.first == middle.faint.first)
    }

    @Test
    func `a uniform band is as wide at its ends as in its middle, and a tapered one is not`() {
        let spine = [[0.0, 50], [100, 50]].map { Picture.Plane.Point<2>($0) }
        let tapered = Self.painted { $0.band(spine, width: 20, .black, 0.5) }
        let uniform = Self.painted { $0.band(spine, width: 20, .black, 0.5, taper: .uniform) }
        #expect(tapered.back.count == 1)
        #expect(uniform.back.count == 1)
        #expect(uniform.back != tapered.back)
    }

    @Test
    func `a camera of no size, or beyond a million times, keeps what it draws at its own size`() {
        for scale in [0.0, 0x1p-20, 0x1p20, .infinity, .nan] {
            #expect(Watercolor.Sheet.rung(Picture.Transform(rows: [[scale, 0, 0], [0, scale, 0]])) == 1)
        }
        #expect(Watercolor.Sheet.rung(Picture.Transform(rows: [[1, 0, 0], [0, 1, 0]])) == 1)
    }

    @Test
    func `a lasting plane half shown is one layer of half opacity`() {
        let half = Self.painted { $0.plane(.translation(x: 0, y: 0), lasting: 0.5) { $0.lit(Self.square, .white) } }
        let whole = Self.painted { $0.plane(.translation(x: 0, y: 0), lasting: 1) { $0.lit(Self.square, .white) } }
        #expect(half.lights == [.layer(Picture.Layer(Picture(whole.lights), opacity: 0.5))])
    }

    @Test
    func `a pen of no speed takes the longest time a line may take`() {
        var still = Watercolor.Pen(clock: 0.45)
        still.speed = 0
        var slow = Watercolor.Pen(clock: 0.45)
        slow.speed = 1
        let drawn = still.drawn(100)
        #expect(drawn == slow.drawn(100))
        #expect(drawn > 0 && drawn < 1)
    }

    @Test
    func `a picture lays the paper, what is placed, and what lies over it, and what lasts whatever the ink`() {
        let sheet = Self.painted { sheet in
            sheet.lift(Self.square[0], radius: 10, strength: 0.5)
            sheet.plane(.translation(x: 0, y: 0), lasting: 1) { sheet in
                sheet.line(Self.square)
                sheet.line(Self.square, weight: .faint)
            }
        }
        let vignette = Watercolor.Vignette(center: Self.square[0], rx: 30, ry: 30, seed: Threefry.Key(seed: 2))
        func elements(_ picture: Picture) -> [Picture.Element] {
            guard case .layer(let layer) = picture.elements.first else { return [] }
            return layer.content.elements
        }
        let laid = elements(Picture(sheet, vignette: vignette))
        #expect(laid.count == 9)
        let bare = elements(Picture(sheet, vignette: vignette, paper: .omitted))
        #expect(bare == Array(laid.dropFirst()))
        let move = Picture.Transform.translation(x: 3, y: 4)
        let over = Picture.Element.falloff(.white, center: Self.square[0], radius: 1, core: 0.5)
        #expect(elements(Picture(sheet, vignette: vignette, placed: move, over: [over], paper: .omitted)) == [.group(Picture.Group(Picture(bare), transform: move)), over])
        #expect(elements(Picture(sheet, vignette: vignette, ink: 0, paper: .omitted)).count == 6)
        #expect(elements(Picture(`Painting Tests`.sheet, vignette: vignette, paper: .omitted)).count == 6)
    }

    @Test
    func `a painting whose pen had a clock is painted anew without one`() {
        let nodes = Watercolor.Nodes()
        func painted(_ clock: Rational?) -> Watercolor.Sheet {
            var sheet = `Reuse Tests`.sheet(nodes, clock: clock)
            sheet.reuse(`Reuse Tests`.Figure(x: 10))
            return sheet
        }
        let begun = painted(0.01)
        let whole = painted(nil)
        #expect(begun.ink != whole.ink)
        #expect(nodes.counted.made == 2)
    }
}

extension `Watercolor.Sheet Tests` {
    static let lists: [any WritableKeyPath<Watercolor.Sheet, [Picture.Element]> & Sendable] = [
        \.back, \.lifts, \.reserves, \.front, \.lights, \.glows, \.ink, \.faint, \.cuts,
    ]

    struct Emptying: Watercolor.Painting, Hashable {
        var list: Int

        func paint(on sheet: inout Watercolor.Sheet) {
            sheet[keyPath: `Watercolor.Sheet Tests`.lists[list]] = []
        }
    }

    static func marked(on nodes: Watercolor.Nodes = Watercolor.Nodes()) -> Watercolor.Sheet {
        var sheet = `Painting Tests`.sheet
        sheet.nodes = nodes
        for list in lists { sheet[keyPath: list] = [.falloff(.white, center: square[0], radius: 5, core: 0.5)] }
        return sheet
    }

    @Test(arguments: lists.indices)
    func `a painting that takes away what lay on the sheet is painted every time and never kept`(list: Int) {
        let nodes = Watercolor.Nodes()
        for _ in 0..<2 {
            var sheet = Self.marked(on: nodes)
            sheet.reuse(Emptying(list: list))
            for other in Self.lists.indices { #expect(sheet[keyPath: Self.lists[other]].isEmpty == (other == list)) }
        }
        #expect(nodes.counted.found == 0)
        #expect(nodes.counted.made == 0)
    }

    @Test
    func `a plane whose body takes away what lay on the sheet still cuts what is left`() {
        var sheet = Self.marked()
        sheet.plane(.translation(x: 0, y: 0)) { sheet in
            for list in Self.lists.dropLast() { sheet[keyPath: list] = [] }
            sheet.cutout(Self.square)
        }
        #expect(sheet.back.count == 2)
        #expect(sheet.front.count == 2)
        #expect(sheet.lights.count == 2)
        #expect(sheet.ink.count == 2)
        #expect(sheet.faint.count == 2)
    }

    @Test(arguments: [-5, -0.0, .nan, .infinity])
    func `a wash of any offset is laid`(offset: Double) {
        var sheet = `Painting Tests`.sheet
        sheet.wash(Self.square, .black, 0.5, offset: offset)
        #expect(sheet.back.count == 1)
    }

    @Test
    func `a wash whose outline is no number is laid`() {
        var sheet = `Painting Tests`.sheet
        sheet.wash([Self.square[0], Self.square[1], Picture.Plane.Point<2>([.nan, .nan])], .black, 0.5, sampling: .linear)
        #expect(sheet.back.count == 1)
    }

    @Test(arguments: [Vector<2, Double>(x: -2, y: 1), Vector(x: 1, y: -2), Vector(x: .nan, y: .nan)])
    func `hatching of any spread draws its lines`(spread: Vector<2, Double>) {
        var sheet = `Painting Tests`.sheet
        sheet.hatch(Self.square[0], Self.square[1], count: 3, spread: spread, length: 20, angle: 1)
        #expect(spread.x.isNaN || sheet.faint.count == 3)
    }
}

extension `Watercolor.Sheet Tests` {
    static let red = Picture.Color(hex: 0xFF0000)

    @Test
    func `a painting shown a hundredth is gone, and one shown ninety-nine is whole`() {
        func painted(_ shown: Double) -> Watercolor.Sheet {
            `Watercolor.Sheet Tests`.painted { $0.paint(Watercolor.Faded(Watercolor.Strokes { $0.lit(Self.square, Self.red) }, shown: shown)) }
        }
        #expect(painted(0.01).lights.isEmpty)
        #expect(painted(0.99).lights == `Watercolor.Sheet Tests`.painted { $0.lit(Self.square, Self.red) }.lights)
        #expect(painted(0.5).lights.count == 1)
        #expect(painted(0.5).glows.isEmpty)
    }

    @Test
    func `what is kept as an image may be one and a half times the paper, and no more`() {
        func kept(_ width: Double) -> Double? {
            var kept: Double?
            _ = `Watercolor.Sheet Tests`.painted { $0.plane(.translation(x: 0, y: 0)) { kept = $0.keeping([Picture.Plane.Point<2>([0, 0]), Picture.Plane.Point<2>([width, 100])]) } }
            return kept
        }
        #expect(kept(150) == 1)
        #expect(kept(150.0.nextUp) == nil)
        var none: Double?
        _ = `Watercolor.Sheet Tests`.painted { $0.plane(.translation(x: 0, y: 0)) { none = $0.keeping([]) } }
        #expect(none == 1)
    }

    @Test
    func `a limb of one point takes nothing from the sheet's chance`() {
        let sheet = `Watercolor.Sheet Tests`.painted { $0.limb([Self.square[0]], width: 4, Self.red, 0.6, size: 2, pen: 1) }
        #expect(sheet.seed == `Painting Tests`.sheet.seed)
    }

    @Test
    func `a line of half a point is no line`() {
        func drawn(_ length: Double) -> Int {
            `Watercolor.Sheet Tests`.painted { $0.line([Picture.Plane.Point<2>([0, 0]), Picture.Plane.Point<2>([length, 0])], sampling: .linear) }.ink.count
        }
        #expect(drawn(0.5) == 0)
        #expect(drawn(0.625) == 1)
    }

    @Test
    func `lines so far away that they have no width stay lines`() {
        let sheet = `Watercolor.Sheet Tests`.painted { sheet in
            sheet.kept = 1
            for _ in 0..<2 { sheet.line([Picture.Plane.Point<2>([1e30, 0]), Picture.Plane.Point<2>([1e30, 1])], sampling: .linear) }
            sheet.settle()
        }
        #expect(sheet.ink.count == 2)
    }

    @Test
    func `a plane in a wet leaves nothing in the lists its painting did not touch`() {
        let drop = Watercolor.Wet.Drop(Self.square[0], rx: 60, ry: 60, start: 1, span: 1)
        let wet = Watercolor.Wet([drop], seed: Threefry.Key(seed: 1), clock: 1.5)
        let sheet = `Watercolor.Sheet Tests`.painted { $0.plane(.translation(x: 0, y: 0), wet: wet) { $0.lit(Self.square, Self.red) } }
        #expect(sheet.lights.count == 1)
        #expect(sheet.back.isEmpty && sheet.front.isEmpty && sheet.ink.isEmpty && sheet.reserves.isEmpty)
    }

    @Test
    func `a line far longer than the paper is broken where its points lie further apart than a break`() {
        let sheet = `Watercolor.Sheet Tests`.painted {
            $0.line([Picture.Plane.Point<2>([0, 0]), Picture.Plane.Point<2>([65536 * 60, 0])], sampling: .linear, gaps: 1)
        }
        #expect(sheet.ink.count > 1000)
    }
}

extension `Watercolor.Sheet Tests` {
    @Test
    func `an occluder and a cutout take away from every list that is laid over the paper`() {
        let occluded = Self.painted { $0.occlude(Self.square) }
        #expect(occluded.front.count == 1)
        #expect([occluded.ink, occluded.faint, occluded.lights, occluded.reserves].allSatisfy { $0 == occluded.front })
        let cut = Self.painted { $0.cutout(all: [Self.square]) }
        #expect(cut.back.count == 1)
        #expect([cut.front, cut.ink, cut.faint, cut.lights].allSatisfy { $0 == cut.back })
    }

    @Test
    func `a pen between two pieces of a line has drawn the pieces before it whole, and nothing of those after`() throws {
        func drawn(_ line: Int, at clock: Rational?) -> [Picture.Element] {
            Self.painted { sheet in
                sheet.pen.clock = clock
                sheet.pen.at = 0
                sheet.line([Picture.Plane.Point<2>([0, 0]), Picture.Plane.Point<2>([400, Double(line)])], width: 1, gaps: 1)
            }.ink
        }
        var between = 0
        for line in 0..<8 {
            let whole = drawn(line, at: nil)
            for step in 1..<30 {
                let clock = try Rational(numerator: step, denominator: 100)
                let begun = drawn(line, at: clock)
                #expect(begun.count <= whole.count)
                #expect(begun.dropLast().elementsEqual(whole.prefix(begun.count).dropLast()))
                if begun.count < whole.count, begun.last == whole.prefix(begun.count).last { between += 1 }
            }
        }
        #expect(between > 0)
    }
}
