import Picture
import Testing
import Threefry
import Watercolor
import Watercolor_Test_Support

@Suite struct `Watercolor.Laws Tests` {}

extension `Watercolor.Laws Tests` {
    struct Dot: Watercolor.Painting {
        func paint(on sheet: inout Watercolor.Sheet) {
            sheet.dot(Picture.Plane.Point<2>([10, 10]), 2)
        }
    }

    struct Wandering: Watercolor.Painting {
        let steps: Steps

        func paint(on sheet: inout Watercolor.Sheet) {
            steps.value += 10
            sheet.dot(Picture.Plane.Point<2>([steps.value, 10]), 2)
        }
    }

    final class Steps {
        var value = 0.0
    }

    struct Scene: Watercolor.Composition {
        var body: some Watercolor.Painting {
            Dot()
        }
    }

    struct Wide: Watercolor.Question {
        var width: Double
        var holds: Bool { width > 100 }
    }

    static var sheet: Watercolor.Sheet {
        Watercolor.Sheet(
            seed: Threefry.Key(seed: 7),
            paper: Watercolor.Paper(
                width: 400,
                height: 200,
                medium: Watercolor.Medium(paper: Picture.Color(hex: 0xFFFFFF), ink: Picture.Color(hex: 0x000000), glow: [Picture.Color(hex: 0xFFE0A0)])
            )
        )
    }

    @Test
    func `a painting paints the same marks on equal sheets`() {
        #expect(Watercolor.Laws.repeats(Dot(), on: Self.sheet))
        #expect(!Watercolor.Laws.repeats(Wandering(steps: Steps()), on: Self.sheet))
    }

    @Test
    func `a composition paints what its body paints`() {
        #expect(Watercolor.Laws.embodies(Scene(), on: Self.sheet))
    }

    @Test
    func `a question holds when it is asked`() {
        #expect(Watercolor.Laws.holds(Wide(width: 400)))
        #expect(!Watercolor.Laws.holds(Wide(width: 40)))
    }
}
