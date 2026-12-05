import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Reuse Tests` {
    /// A small figure: a cut, two washes, lines the pen draws in, a hatch that takes chances.
    struct Figure: Watercolor.Painting, Hashable {
        var x: Double

        func paint(on sheet: inout Watercolor.Sheet) {
            let P = { (x: Double, y: Double) in Picture.Plane.Point<2>([x, y]) }
            let body = [P(x, 10), P(x + 30, 12), P(x + 28, 50), P(x + 2, 48)]
            sheet.cutout(body)
            sheet.wash(body, Picture.Color(hex: 0x7A8B99), 0.6, on: .front)
            sheet.lift(P(x + 15, 30), radius: 12, strength: 0.5)
            sheet.line(body, closure: .closed)
            sheet.line([P(x, 60), P(x + 200, 64)], width: 1.4)
            sheet.hatch(P(x, 70), P(x + 40, 70), count: 5, spread: .init(x: 2, y: 2), length: 8, angle: 1)
            sheet.dot(P(x + 10, 20), 1.5)
            sheet.glow(P(x + 15, 30), radius: 20)
        }
    }

    /// A painting that asks the frame something a pen cannot answer.
    struct Asking: Watercolor.Painting, Hashable {
        func paint(on sheet: inout Watercolor.Sheet) {
            let value = Self.answer
            sheet.ask(Answered(value: value))
            sheet.dot(Picture.Plane.Point<2>([value, 10]), 2)
        }

        @TaskLocal static var answer = 1.0
    }

    struct Answered: Watercolor.Question {
        var value: Double
        var holds: Bool { Asking.answer == value }
    }

    struct Scene: Watercolor.Composition {
        var x: Double

        var body: some Watercolor.Painting {
            Figure(x: 10)
            Watercolor.Strokes { sheet in sheet.dot(Picture.Plane.Point<2>([5, 5]), 1) }
            Figure(x: x).pen(0.4)
            Figure(x: 120).undrawn()
        }
    }

    static func sheet(_ table: Watercolor.Nodes, clock: Rational? = nil) -> Watercolor.Sheet {
        var sheet = Watercolor.Sheet(
            seed: Threefry.Key(seed: 7),
            paper: Watercolor.Paper(
                width: 400,
                height: 200,
                medium: Watercolor.Medium(paper: Picture.Color(hex: 0xFFFFFF), ink: Picture.Color(hex: 0x000000), glow: [Picture.Color(hex: 0xFFE0A0)])
            )
        )
        sheet.nodes = table
        sheet.pen.clock = clock
        return sheet
    }

    /// Everything a painting leaves on a sheet: its marks on every pass and the state the next painting finds.
    static func same(_ one: Watercolor.Sheet, _ other: Watercolor.Sheet) -> Bool {
        one.back == other.back && one.lifts == other.lifts && one.reserves == other.reserves && one.front == other.front && one.lights == other.lights
            && one.glows == other.glows && one.ink == other.ink && one.faint == other.faint && one.cuts == other.cuts
            && one.seed == other.seed && one.chance == other.chance && one.pen == other.pen
    }

    static func painted(_ table: Watercolor.Nodes, clock: Rational? = nil, x: Double = 60) -> Watercolor.Sheet {
        var sheet = Self.sheet(table, clock: clock)
        sheet.plane(Picture.Transform.translation(x: 3, y: 4)) { $0.paint(Scene(x: x)) }
        return sheet
    }

    @Test
    func `a reused painting gives the sheet what a fresh one gives`() {
        let table = Watercolor.Nodes()
        let first = Self.painted(table)
        let second = Self.painted(table)
        let fresh = Self.painted(Watercolor.Nodes())
        #expect(Self.same(first, fresh))
        #expect(Self.same(second, fresh))
        #expect(table.counted.found == 3)
        #expect(table.counted.made == 3)
    }

    @Test
    func `a painting whose arguments changed is painted, the others around it are not`() {
        let table = Watercolor.Nodes()
        _ = Self.painted(table)
        let moved = Self.painted(table, x: 61)
        #expect(Self.same(moved, Self.painted(Watercolor.Nodes(), x: 61)))
        #expect(table.counted.found == 2)
        #expect(table.counted.made == 4)
    }

    @Test(arguments: [0.0, 0.3, 0.45, 0.9, 1.6, 2.5, 30] as [Rational])
    func `a painting the pen is drawing is reused only where the pen answers the same`(clock: Rational) {
        let table = Watercolor.Nodes()
        for earlier: Rational in [0.0, 0.2, 0.45, 1.1, 2.5, 8] {
            _ = Self.painted(table, clock: earlier)
        }
        #expect(Self.same(Self.painted(table, clock: clock), Self.painted(Watercolor.Nodes(), clock: clock)))
    }

    @Test
    func `a painting the pen has finished is reused on every later frame`() {
        let table = Watercolor.Nodes()
        _ = Self.painted(table, clock: 20)
        let before = table.counted
        #expect(Self.same(Self.painted(table, clock: 31), Self.painted(Watercolor.Nodes(), clock: 31)))
        #expect(table.counted.made == before.made)
        #expect(table.counted.found == before.found + 3)
    }

    @Test
    func `a painting is reused only while what it asked is answered the same`() {
        let table = Watercolor.Nodes()
        var first = Self.sheet(table)
        first.paint { Asking() }
        var second = Self.sheet(table)
        var fresh = Self.sheet(Watercolor.Nodes())
        Asking.$answer.withValue(2) {
            second.paint { Asking() }
            fresh.paint { Asking() }
        }
        var third = Self.sheet(table)
        third.paint { Asking() }
        #expect(Self.same(second, fresh))
        #expect(Self.same(third, first))
        #expect(!Self.same(first, second))
        #expect(table.counted.found == 1)
        #expect(table.counted.made == 2)
    }

    @Test
    func `frames painted out of order on one table each get what a fresh sheet gives`() throws {
        let table = Watercolor.Nodes()
        try (0..<48).forEach { place in
            let clock = try Rational(numerator: place * 19 % 48 / 2, denominator: 12)
            #expect(Self.same(Self.painted(table, clock: clock), Self.painted(Watercolor.Nodes(), clock: clock)))
        }
    }

    @Test
    func `what faces the other way is mirrored, its tilt too`() {
        let quarter = Angle.Radian.Value<Double>(Double.pi / 2)
        func spot(facing: Double) -> Vector<2, Double> {
            Picture.Transform(at: Picture.Plane.Point<2>([10, 20]), scale: 2, facing: facing, turn: quarter).applied(to: Vector([3, 0]))
        }
        #expect(abs(spot(facing: 1)[0] - 10) < 1e-9 && abs(spot(facing: 1)[1] - 26) < 1e-9)
        #expect(abs(spot(facing: -1)[0] - 10) < 1e-9 && abs(spot(facing: -1)[1] - 26) < 1e-9)
        let level = Picture.Transform(at: Picture.Plane.Point<2>([10, 20]), scale: 2, facing: -1).applied(to: Vector([3, 1]))
        #expect(level[0] == 4 && level[1] == 22)
    }

    @Test
    func `a placed painting that only moved is the painting painted before, moved`() {
        func marks(at x: Double) -> (content: [Picture.Element], transform: Picture.Transform)? {
            var sheet = Self.sheet(Watercolor.Nodes())
            sheet.plane(Picture.Transform.translation(x: 0, y: 0)) { $0.paint(Figure(x: 10).placed(at: Picture.Plane.Point<2>([x, 5]))) }
            guard case .group(let plane) = sheet.front.last, case .group(let placed) = plane.content.elements.last else { return nil }
            return (placed.content.elements, placed.transform)
        }
        let here = marks(at: 10)
        let there = marks(at: 17.3)
        #expect(here != nil && here?.content == there?.content)
        #expect(here?.transform == Picture.Transform.translation(x: 10, y: 5))
        #expect(there?.transform == Picture.Transform.translation(x: 17.3, y: 5))
    }

    @Test
    func `a placed painting is painted once however often it moves, and leaves the sheet as the painting itself does`() {
        let table = Watercolor.Nodes()
        func sheet(at x: Double) -> Watercolor.Sheet {
            var sheet = Self.sheet(table)
            sheet.plane(Picture.Transform.translation(x: 0, y: 0)) { $0.paint(inner: Watercolor.Placed(Figure(x: 10), by: .translation(x: x, y: 5))) }
            return sheet
        }
        let first = sheet(at: 10)
        let made = table.counted.made
        let second = sheet(at: 20)
        #expect(table.counted.made == made + 1)
        #expect(first.seed == second.seed && first.chance == second.chance && first.pen == second.pen)
        #expect(table.counted.found == 1)
    }
}
