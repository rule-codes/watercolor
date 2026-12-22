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

extension `Painting Tests` {
    static let square = [[20.0, 20], [60, 20], [60, 60], [20, 60]].map { Picture.Plane.Point<2>($0) }
    static let warm = Picture.Color(hex: 0xFFE0A0)

    struct Block: Watercolor.Painting {
        func paint(on sheet: inout Watercolor.Sheet) {
            sheet.wash(`Painting Tests`.square, Picture.Color(hex: 0x336699), 0.5)
            sheet.dot(`Painting Tests`.square[0], 2)
        }
    }

    struct Curious: Watercolor.Painting, Hashable {
        func paint(on sheet: inout Watercolor.Sheet) {
            guard sheet.asking != nil else { return }
            sheet.dot(`Painting Tests`.square[0], 2)
        }
    }

    @Test
    func `a faded painting is whole when fully shown, absent when not, and one dimmed layer between`() {
        var plain = Self.sheet
        plain.paint(Block())
        var whole = Self.sheet
        whole.paint(Watercolor.Faded(Block(), shown: 1))
        var gone = Self.sheet
        gone.paint(Watercolor.Faded(Block(), shown: 0))
        var half = Self.sheet
        half.paint(Watercolor.Faded(Block(), shown: 0.5))
        #expect(whole.back == plain.back)
        #expect(whole.ink == plain.ink)
        #expect(gone.back.isEmpty)
        #expect(gone.ink.isEmpty)
        #expect(half.back.count == 1)
        #expect(half.back != plain.back)
        #expect(half.ink.count == 1)
        #expect(half.ink != plain.ink)
    }

    @Test
    func `a glint lights one spot, and a glow of no strength gives none`() {
        var sheet = Self.sheet
        sheet.paint(Watercolor.Glint(at: Self.square[0], strength: 0.5, radius: 20, tint: Self.warm))
        #expect(sheet.lights == [.falloff(Self.warm.with(alpha: 0.5), center: Self.square[0], radius: 20, core: 0.4)])
        sheet.paper.medium.glow = [Self.warm, Self.warm, Self.warm]
        sheet.paint(Watercolor.Glow(at: Self.square[0], radius: 20, strength: 0))
        #expect(sheet.glows.isEmpty)
        sheet.paint(Watercolor.Glow(at: Self.square[0], radius: 20, strength: 1))
        #expect(sheet.glows.count == 3)
    }

    @Test
    func `a shadow is washed in front of what lies behind`() {
        var sheet = Self.sheet
        sheet.paint(Watercolor.Shadow(under: Self.square[0], rx: 30, tint: Self.warm))
        #expect(sheet.front.count == 1)
        #expect(sheet.back.isEmpty)
    }

    @Test
    func `a path is washed behind and edged in ink, and a lifted one comes in front with its paper kept`() {
        let spine = [[0.0, 50], [60, 30], [120, 50]].map { Picture.Plane.Point<2>($0) }
        var flat = Self.sheet
        flat.paint(Watercolor.Path(spine, near: 8, far: 20, Self.warm, 0.6))
        var lifted = Self.sheet
        lifted.paint(Watercolor.Path(spine, near: 8, far: 20, Self.warm, 0.6, edges: false, lift: 0.5))
        var none = Self.sheet
        none.paint(Watercolor.Path([], near: 8, far: 20, Self.warm, 0.6))
        #expect(!flat.back.isEmpty)
        #expect(!flat.ink.isEmpty)
        #expect(flat.front.isEmpty)
        #expect(flat.reserves.isEmpty)
        #expect(!lifted.front.isEmpty)
        #expect(lifted.back.isEmpty)
        #expect(lifted.ink.isEmpty)
        #expect(lifted.reserves.count == 1)
        #expect(none.back.isEmpty)
        #expect(none.ink.isEmpty)
    }

    @Test
    func `outlines cut out together are one cut, and none at no strength`() {
        let other = Self.square.map { $0.translated(x: 50, y: 0) }
        var sheet = Self.sheet
        sheet.cutout(all: [Self.square, other], strength: 0)
        #expect(sheet.cuts.isEmpty)
        sheet.cutout(all: [Self.square, other], strength: 0.5)
        #expect(sheet.cuts.count == 1)
        #expect(sheet.back.count == 1)
    }

    @Test
    func `a lit shape is a flat light, and a blurred one is not the same`() {
        var sharp = Self.sheet
        sharp.lit(Self.square, Self.warm)
        var soft = Self.sheet
        soft.lit(Self.square, Self.warm, blur: 2)
        #expect(sharp.lights.count == 1)
        #expect(soft.lights.count == 1)
        #expect(sharp.lights != soft.lights)
    }

    @Test
    func `a painting is asked about only while it is made to be kept`() {
        var direct = Self.sheet
        Curious().paint(on: &direct)
        var kept = Self.sheet
        kept.reuse(Curious())
        #expect(direct.ink.isEmpty)
        #expect(kept.ink.count == 1)
    }

    @Test
    func `a group takes either branch and what is only sometimes available`() {
        for first in [true, false] {
            let group = Watercolor.Group {
                Block()
                if first { Dot(x: 1) } else { Dot(x: 2) }
                if #available(macOS 27, iOS 27, tvOS 27, watchOS 27, visionOS 27, *) { Dot(x: 3) }
            }
            var sheet = Self.sheet
            sheet.paint(group)
            #expect(group.parts.count == 3)
            #expect(sheet.ink.count == 3)
        }
        #expect(Watercolor.Group(Block()).parts.count == 1)
        let nested = Watercolor.Group {
            Watercolor.Group(Block())
            Dot(x: 1)
        }
        #expect(nested.parts.count == 2)
    }

    @Test
    func `a brisk pen has drawn more of a line than a plain one at the same moment`() {
        var plain = Watercolor.Pen(clock: 0.1)
        var brisk = Watercolor.Pen.brisk
        brisk.clock = 0.1
        let slow = plain.drawn(1300)
        let fast = brisk.drawn(1300)
        #expect(fast > slow)
    }

    @Test
    func `a wet with no clock shows its drops fully spread, and a wet with no drops is nowhere open`() {
        let drop = Watercolor.Wet.Drop(Self.square[0], rx: 40, ry: 40, start: -10, span: 1)
        let key = Threefry.Key(seed: 3)
        #expect(Watercolor.Wet([drop], seed: key, clock: nil).reveal == Watercolor.Wet([drop], seed: key, clock: 0).reveal)
        #expect(Watercolor.Wet([], seed: key, clock: 0).open == 0)
    }

    @Test
    func `a wash given only its drops has the seed zero and sinks at once`() {
        let wash = Watercolor.Wet.Wash([])
        #expect(wash.seed == 0)
        #expect(wash.sink == .zero)
    }
}
