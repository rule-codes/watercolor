import Cardinal
import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Wet Tests` {
    @Test
    func `a drop runs in, holds dry, and sinks back to nothing`() {
        let drop = Watercolor.Wet.Drop(
            Picture.Plane.Point<2>([0, 0]),
            rx: 1,
            ry: 1,
            start: 0,
            span: 1,
            sink: 3,
            drain: 0.5
        )
        let seed = Threefry.Key(seed: 1)
        #expect(Watercolor.Wet([drop], seed: seed, clock: -0.1).untouched)
        #expect(Watercolor.Wet([drop], seed: seed, clock: 2).dry)
        #expect(Watercolor.Wet([drop], seed: seed, clock: 3.6).untouched)
        #expect(Watercolor.Wet([drop], seed: seed, clock: nil).dry)
    }

    @Test
    func `what no drop reaches comes as the drops dry and goes as they drain, never at once`() {
        let drop = Watercolor.Wet.Drop(Picture.Plane.Point<2>([0, 0]), rx: 1, ry: 1, start: 0, span: 1, sink: 3, drain: 0.5)
        let open = ([0.5, 0.75, 0.999, 2, 3.001, 3.125, 3.25] as [Rational]).map { clock in
            Watercolor.Wet([drop], seed: Threefry.Key(seed: 1), clock: clock).open
        }
        #expect(open[0] == 0 && open[1] == 0.5 && open[2] > 0.99 && open[3] == 1 && open[4] > 0.99 && open[5] == 0.5 && open[6] == 0)
    }

    @Test
    func `a pen draws a line on over its length and holds it drawn`() {
        var pen = Watercolor.Pen(clock: 0.05)
        #expect(pen.drawn(100) < 1)
        var still = Watercolor.Pen()
        #expect(still.drawn(100) == 1)
    }

    @Test
    func `paper scales cleanly to arbitrary dimensions`() {
        let medium = Watercolor.Medium(paper: .white, ink: .black, glow: [.white, .white, .white])
        let paper = Watercolor.Paper(width: 1920, height: 1080, medium: medium)
        #expect(paper.sheet().count == 2)
        let band = paper.band(top: 600)
        if case .layer = band {
            #expect(Bool(true))
        } else {
            Issue.record("expected layer element from paper.band")
        }
    }

    @Test
    func `a sheet drawn twice is the same picture`() {
        let medium = Watercolor.Medium(paper: .white, ink: .black, glow: [.white, .white, .white])
        let paper = Watercolor.Paper(width: 640, height: 480, medium: medium)
        func drawn() -> Picture {
            var sheet = Watercolor.Sheet(seed: Threefry.Key(seed: 3), paper: paper)
            sheet.wash(
                Picture.Plane.Ellipse.points(center: Picture.Plane.Point<2>([100, 100]), rx: 60, ry: 40),
                .black,
                0.5
            )
            sheet.line([Picture.Plane.Point<2>([10, 10]), Picture.Plane.Point<2>([200, 40])])
            return Picture(
                sheet,
                vignette: Watercolor.Vignette(
                    center: Picture.Plane.Point<2>([100, 100]),
                    rx: 90,
                    ry: 90,
                    seed: Threefry.Key(seed: 2)
                )
            )
        }
        #expect(drawn() == drawn())
    }

    @Test
    func `the paper's grain is the same under every scene's vignette`() {
        let medium = Watercolor.Medium(paper: .white, ink: .black, glow: [.white, .white, .white])
        let paper = Watercolor.Paper(width: 640, height: 480, medium: medium)
        func grain(_ seed: Threefry.Key) -> [Picture.Effect] {
            let vignette = Watercolor.Vignette(center: Picture.Plane.Point<2>([320, 240]), rx: 200, ry: 150, seed: seed)
            let picture = Picture(Watercolor.Sheet(seed: Threefry.Key(seed: 3), paper: paper), vignette: vignette)
            guard case .layer(let layer) = picture.elements.first else { return [] }
            return layer.effects
        }
        #expect(!grain(Threefry.Key(seed: 2)).isEmpty)
        #expect(grain(Threefry.Key(seed: 2)) == grain(Threefry.Key(seed: 5)))
    }
}
