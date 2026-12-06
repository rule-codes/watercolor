import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Painting Tests` {
    struct Dot: Watercolor.Painting {
        var x: Double

        func paint(on sheet: inout Watercolor.Sheet) {
            sheet.dot(Picture.Plane.Point<2>([x, 10]), 2)
        }
    }

    struct Row: Watercolor.Composition {
        var count: Int

        var body: some Watercolor.Painting {
            for index in 0..<count {
                Dot(x: Double(index) * 10)
            }
            if count > 2 {
                Watercolor.Strokes { sheet in sheet.dot(Picture.Plane.Point<2>([0, 0]), 1) }
            }
        }
    }

    static var sheet: Watercolor.Sheet {
        Watercolor.Sheet(
            seed: Threefry.Key(seed: 1),
            paper: Watercolor.Paper(
                width: 100,
                height: 100,
                medium: Watercolor.Medium(paper: Picture.Color(hex: 0xFFFFFF), ink: Picture.Color(hex: 0x000000), glow: [])
            )
        )
    }

    @Test
    func `a composition paints its parts in order, as painting them by hand does`() {
        var declared = Self.sheet
        declared.paint(Row(count: 3))
        var byHand = Self.sheet
        for element in [0.0, 10, 20] { byHand.dot(Picture.Plane.Point<2>([element, 10]), 2) }
        byHand.dot(Picture.Plane.Point<2>([0, 0]), 1)
        #expect(declared.ink == byHand.ink)
        #expect(declared.ink.count == 4)
    }

    @Test
    func `a builder leaves out what its conditions leave out`() {
        var sheet = Self.sheet
        sheet.paint(Row(count: 2))
        #expect(sheet.ink.count == 2)
    }
}

extension `Painting Tests` {
    @Test
    func `a pen entry moves the pen before its painting and applies to a single prop`() {
        var sheet = Self.sheet
        sheet.paint {
            Dot(x: 0)
            Dot(x: 10).pen(2.5)
        }
        #expect(sheet.pen.at >= 2.5)
        #expect(sheet.ink.count == 2)
    }

    @Test
    func `a part cuts what is under it and inks its outline, and a limb needs a spine of two points`() {
        let square = [(10.0, 10.0), (40, 10), (40, 40), (10, 40)].map { Picture.Plane.Point<2>([$0.0, $0.1]) }
        let red = Picture.Color(hex: 0xFF0000)
        var inked = Self.sheet
        inked.part(square, red, 0.6, size: 2, pen: 1)
        var plain = Self.sheet
        plain.part(square, red, 0.6, size: 2, pen: 0, under: .kept)
        #expect(inked.cuts.count == 1)
        #expect(plain.cuts.isEmpty)
        #expect(!plain.front.isEmpty)
        #expect(plain.ink.isEmpty)
        #expect(!inked.ink.isEmpty)
        var none = Self.sheet
        none.limb([square[0]], width: 4, red, 0.6, size: 2, pen: 1)
        #expect(none.front.isEmpty)
        var limb = Self.sheet
        limb.limb([square[0], square[1]], width: 4, red, 0.6, size: 2, pen: 1)
        #expect(!limb.front.isEmpty)
    }

    @Test
    func `a painting soaked in a wet that has not spread leaves nothing, and all of itself once dry`() {
        let centre = Picture.Plane.Point<2>([10, 10])
        let drops = [Watercolor.Wet.Drop(centre, rx: 40, ry: 40, start: 1, span: 1)]
        let disc = Watercolor.Strokes { sheet in
            sheet.wash(Picture.Plane.Ellipse.points(center: centre, rx: 5, ry: 5, count: 8), Picture.Color(hex: 0x336699), 0.5)
        }
        var early = Self.sheet
        early.paint(disc.wet(Watercolor.Wet(drops, seed: Threefry.Key(seed: 3), clock: 0)))
        var still = Self.sheet
        still.paint(disc.wet(Watercolor.Wet(drops, seed: Threefry.Key(seed: 3), clock: nil)))
        #expect(early.back.isEmpty)
        #expect(!still.back.isEmpty)
    }
}

extension `Painting Tests` {
    @Test
    func `a painting made aside leaves the pen as it was, and an entry's gap and speed end with it`() {
        var sheet = Self.sheet
        sheet.pen.clock = 0
        sheet.pen.at = 2
        let before = sheet.pen
        sheet.paint(Dot(x: 10).pen(5).aside())
        #expect(sheet.pen == before)
        sheet.paint(Dot(x: 20).undrawn())
        #expect(sheet.pen == before)
        sheet.paint(Dot(x: 30).pen(gap: 0.5, speed: 10))
        #expect(sheet.pen.gap == before.gap)
        #expect(sheet.pen.speed == before.speed)
        #expect(sheet.ink.count == 1)
    }
}

extension `Painting Tests` {
    @Test
    func `an occluder takes back the paper kept under it, and no light`() {
        var sheet = Self.sheet
        let square = [[20.0, 20], [60, 20], [60, 60], [20, 60]].map { Picture.Plane.Point<2>($0) }
        sheet.lift(shape: square, strength: 0.9)
        sheet.lift(square[0], radius: 30, strength: 0.9)
        sheet.occlude(square)
        #expect(sheet.reserves.count == 2)
        #expect(sheet.reserves.last == sheet.front.last)
        #expect(sheet.lifts.count == 1)
    }
}

extension `Painting Tests` {
    @Test
    func `what is run in wet hides and keeps no paper before its wash comes or once it is gone`() {
        let square = [[20.0, 20], [60, 20], [60, 60], [20, 60]].map { Picture.Plane.Point<2>($0) }
        var drop = Watercolor.Wet.Drop(square[0], rx: 60, ry: 60, start: 1, span: 1)
        drop.sink = 4
        drop.drain = 1
        func painted(at clock: Rational) -> Watercolor.Sheet {
            var sheet = Self.sheet
            sheet.plane(.translation(x: 0, y: 0), wet: Watercolor.Wet([drop], seed: Threefry.Key(seed: 1), clock: clock)) {
                $0.lift(shape: square, strength: 0.9)
                $0.cutout(square)
            }
            return sheet
        }
        for bare in [painted(at: 0.5), painted(at: 5.5)] {
            #expect(bare.reserves.isEmpty)
            #expect(bare.back.isEmpty)
        }
        #expect(!painted(at: 1.5).reserves.isEmpty)
        #expect(!painted(at: 1.5).back.isEmpty)
    }

    @Test
    func `a glow run in wet comes in with its wash and drains with it`() {
        let centre = Picture.Plane.Point<2>([40, 40])
        var drop = Watercolor.Wet.Drop(centre, rx: 60, ry: 60, start: 1, span: 1)
        drop.sink = 4
        drop.drain = 1
        func painted(at clock: Rational) -> Watercolor.Sheet {
            var sheet = Self.sheet
            sheet.plane(.translation(x: 0, y: 0), wet: Watercolor.Wet([drop], seed: Threefry.Key(seed: 1), clock: clock)) {
                $0.shine(centre, Picture.Color(hex: 0xFFE0A0), radius: 20, core: 0.5)
            }
            return sheet
        }
        #expect(painted(at: 0.5).glows.isEmpty)
        #expect(painted(at: 5.5).glows.isEmpty)
        #expect(!painted(at: 1.5).glows.isEmpty)
    }
}

extension `Painting Tests` {
    @Test
    func `a wash is kept as an image of itself until the camera makes it much larger than the frame`() {
        let wide = [[0.0, 0], [100, 0], [100, 80], [0, 80]].map { Picture.Plane.Point<2>($0) }
        func kept(at zoom: Double) -> Double? {
            var sheet = Watercolor.Sheet(seed: Threefry.Key(seed: 1), paper: Watercolor.Paper(width: 100, height: 100, medium: Self.sheet.medium))
            var kept: Double?
            sheet.plane(Picture.Transform(rows: [[zoom, 0, 0], [0, zoom, 0]])) { kept = $0.keeping(wide) }
            return kept
        }
        #expect(kept(at: 1) != nil)
        #expect(kept(at: 3) == nil)
    }
}
