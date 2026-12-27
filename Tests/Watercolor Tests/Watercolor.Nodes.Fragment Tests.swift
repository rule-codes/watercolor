import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Watercolor.Nodes.Fragment Tests` {
    struct Around: Watercolor.Painting, Hashable {
        var name: Int

        func paint(on sheet: inout Watercolor.Sheet) { sheet.reuse(`Reuse Tests`.Asking()) }
    }

    struct Timed: Watercolor.Painting, Hashable {
        func paint(on sheet: inout Watercolor.Sheet) {
            sheet.pen.clock = 1
            sheet.dot(Picture.Plane.Point<2>([10, 10]), 2)
            sheet.pen.clock = nil
        }
    }

    @Test(arguments: [[1], [2]])
    func `a painting is painted anew when what a painting inside it asked is answered otherwise`(before: [Int]) {
        let nodes = Watercolor.Nodes()
        func painted(_ name: Int, on nodes: Watercolor.Nodes) -> Watercolor.Sheet {
            var sheet = `Reuse Tests`.sheet(nodes)
            sheet.reuse(Around(name: name))
            return sheet
        }
        for name in before + [1] { _ = painted(name, on: nodes) }
        `Reuse Tests`.Asking.$answer.withValue(2) {
            #expect(`Reuse Tests`.same(painted(1, on: nodes), painted(1, on: Watercolor.Nodes())))
        }
    }

    @Test
    func `a painting that sets its own clock on a sheet without one is painted every time`() {
        let nodes = Watercolor.Nodes()
        for _ in 0..<2 {
            var sheet = `Reuse Tests`.sheet(nodes)
            sheet.reuse(Timed())
            #expect(sheet.ink.count == 1)
        }
        #expect(nodes.counted.found == 0)
    }

    @Test
    func `a painting made aside is still drawn by the pen, and one made undrawn is whole`() {
        let line = Watercolor.Strokes { sheet in
            sheet.line([Picture.Plane.Point<2>([0, 0]), Picture.Plane.Point<2>([90, 0])], gaps: 0)
        }
        func painted(_ clock: Rational?, _ painting: some Watercolor.Painting) -> [Picture.Element] {
            var sheet = `Reuse Tests`.sheet(Watercolor.Nodes(), clock: clock)
            sheet.paint(painting)
            return sheet.ink
        }
        #expect(painted(0.05, line.aside()) == painted(0.05, line))
        #expect(painted(0.05, line.aside()) != painted(nil, line))
        #expect(painted(0.05, line.undrawn()) == painted(nil, line))
    }
}
