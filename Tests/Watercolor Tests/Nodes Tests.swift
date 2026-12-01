import Picture
import Testing
import Threefry
import Watercolor

@Suite
struct `Nodes Tests` {
    static func point(_ x: Double, _ y: Double) -> Picture.Plane.Point<2> {
        Picture.Plane.Point<2>([x, y])
    }

    /// A small painting with washes, lines, a dot and a cut, painted on a sheet.
    static func painted(on nodes: Watercolor.Nodes = Watercolor.Nodes(), in plane: Bool = true) -> Watercolor.Sheet {
        var sheet = `Painting Tests`.sheet
        sheet.nodes = nodes
        let paint = { (sheet: inout Watercolor.Sheet) in
            sheet.wash([point(10, 10), point(60, 12), point(58, 50), point(12, 48)], Picture.Color(hex: 0x6688AA), 0.6)
            sheet.line([point(10, 10), point(40, 30), point(70, 20)])
            sheet.line([point(12, 60), point(30, 70), point(80, 64)], weight: .faint)
            sheet.dot(point(50, 50), 2)
            sheet.cutout([point(20, 20), point(30, 20), point(30, 30), point(20, 30)], sampling: .linear)
            sheet.line([point(5, 80), point(60, 90)])
            sheet.line([point(8, 85), point(64, 95)])
        }
        if plane { sheet.plane(Picture.Transform(rows: [[1.4, 0, 3], [0, 1.4, -2]]), paint) } else { paint(&sheet) }
        return sheet
    }

    @Test(arguments: [true, false])
    func `a sheet paints the same picture every time, whatever its nodes have seen`(plane: Bool) {
        let first = Self.painted(in: plane)
        let nodes = Watercolor.Nodes()
        _ = Self.painted(on: nodes, in: !plane)
        for _ in 0..<2 {
            let again = Self.painted(on: nodes, in: plane)
            #expect(again.back == first.back)
            #expect(again.front == first.front)
            #expect(again.ink == first.ink)
            #expect(again.faint == first.faint)
        }
    }

    @Test
    func `a plane hands a wash over as an image of itself and lines that follow one another as one image`() {
        let kept = Self.painted()
        let plain = Self.painted(in: false)
        func images(_ elements: [Picture.Element]) -> Int {
            elements.reduce(0) { count, element in
                switch element {
                case .shape(let shape):
                    if case .image = shape.fill?.paint { return count + 1 }
                    return count

                case .group(let group): return count + images(group.content.elements)
                case .layer(let layer): return count + images(layer.content.elements)
                case .sprites, .scene, .pane: return count
                }
            }
        }
        #expect(images(plain.back) == 0)
        #expect(images(plain.ink) == 0)
        #expect(images(kept.back) == 1)
        #expect(images(kept.ink) == 2)
    }

    @Test
    func `The step of the ladder a plane is kept at is at least the camera's scale and less than a cube root of two above it`() {
        for scale in [0.31, 0.5, 1, 1.2, 2.18, 2.935, 7.7] {
            let rung = Watercolor.Sheet.rung(Picture.Transform(rows: [[scale, 0, 10], [0, scale, -4]]))
            #expect(rung >= scale)
            #expect(rung < scale * 1.26)
        }
    }
}
