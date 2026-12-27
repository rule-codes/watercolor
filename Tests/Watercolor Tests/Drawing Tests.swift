import Picture
import Rational
import Testing
import Threefry
import Watercolor

@Suite
struct `Drawing Tests` {
    static func point(_ x: Double, _ y: Double) -> Picture.Plane.Point<2> { Picture.Plane.Point<2>([x, y]) }
    static let square = [point(20, 20), point(60, 20), point(60, 60), point(20, 60)]
    static let spine = [point(0, 50), point(100, 30), point(200, 50)]
    static let still = Picture.Transform.translation(x: 0, y: 0)

    static func painted(_ paint: (inout Watercolor.Sheet) -> Void) -> Watercolor.Sheet {
        var sheet = `Painting Tests`.sheet
        paint(&sheet)
        return sheet
    }

    static func wet(_ clock: Rational?) -> Watercolor.Wet {
        let drop = Watercolor.Wet.Drop(point(40, 40), rx: 30, ry: 30, start: 1, span: 1, sink: 4, drain: 1)
        return Watercolor.Wet([drop], seed: Threefry.Key(seed: 4), clock: clock)
    }

    static func stroke(_ sheet: inout Watercolor.Sheet, _ y: Double) { sheet.line([point(0, y), point(9, y)]) }

    static var strokes: Watercolor.Strokes {
        Watercolor.Strokes { sheet in
            stroke(&sheet, 50)
            stroke(&sheet, 60)
        }
    }

    enum Form: String, CaseIterable {
        case wash, `wash laid soft`, `wash without a pool`, line, `line without gaps`, `closed line`, `faint line`, `begun line`
        case path, `lifted path`, band, part, limb, `lit shape`, dot, paper, vignette, picture
        case group, faded, placed, reused, nested, single, interrupted, lasting, spreading, open, draining, `soaked light`
    }

    static func outline(_ form: Form) -> String {
        switch form {
        case .wash: return Outline.of(painted { $0.wash(square, .black, 0.5) })
        case .`wash laid soft`: return Outline.of(painted { $0.wash(square, .black, 0.5, pool: 0.5, blur: 1.8, blots: 0) })
        case .`wash without a pool`: return Outline.of(painted { $0.wash(square, .black, 0.5, pool: 0, blots: 0) })
        case .line: return Outline.of(painted { sheet in for y in 0..<3 { sheet.line(spine.map { $0.translated(x: 0, y: Double(y) * 50) }) } })
        case .`line without gaps`: return Outline.of(painted { $0.line(spine, gaps: 0) })
        case .`closed line`: return Outline.of(painted { $0.line(square, closure: .closed, gaps: 0) })
        case .`faint line`: return Outline.of(painted { sheet in for y in 0..<3 { sheet.line(spine.map { $0.translated(x: 0, y: Double(y) * 50) }, gaps: 0, weight: .faint) } })

        case .`begun line`:
            return Outline.of(
                painted { sheet in
                    sheet.pen.clock = 0.08
                    for y in 0..<6 {
                        sheet.pen.at = 0
                        sheet.line(spine.map { $0.translated(x: 0, y: Double(y) * 50) })
                    }
                }
            )

        case .path: return Outline.of(painted { $0.paint(Watercolor.Path(spine, near: 8, far: 20, .black, 0.6)) })
        case .`lifted path`: return Outline.of(painted { $0.paint(Watercolor.Path(spine, near: 8, far: 20, .black, 0.6, edges: false, lift: 0.5)) })

        case .band:
            return Outline.of(
                painted { sheet in
                    sheet.band([point(0, 10), point(4, 10)], width: 20, .black, 0.5)
                    sheet.band([point(0, 10), point(4, 10)], width: 20, .black, 0.5, taper: .uniform)
                }
            )

        case .part: return Outline.of(painted { $0.part(square, .black, 0.6, size: 2, pen: 1) })
        case .limb: return Outline.of(painted { $0.limb(spine, width: 8, .black, 0.6, size: 2, pen: 1) })

        case .`lit shape`:
            return Outline.of(
                painted { sheet in
                    sheet.lit(square, .white)
                    sheet.lit(square, .white, blur: 2)
                }
            )

        case .dot: return Outline.of(painted { $0.dot(square[0], 2) })
        case .paper: return Outline.of(`Painting Tests`.sheet.paper.sheet() + [`Painting Tests`.sheet.paper.band(top: 40)])

        case .vignette:
            let vignette = Watercolor.Vignette(center: point(50, 50), rx: 30, ry: 20, seed: Threefry.Key(seed: 2))
            return Outline.of([vignette.mask(), vignette.mask(grow: 2, soft: 3, inset: 4)] + vignette.boundary().elements)

        case .picture:
            var sheet = `Painting Tests`.sheet
            sheet.kept = 1
            sheet.back = [.falloff(.white, center: square[0], radius: 1)]
            sheet.lift(shape: square, strength: 0.5)
            strokes.paint(on: &sheet)
            let vignette = Watercolor.Vignette(center: point(50, 50), rx: 30, ry: 20, seed: Threefry.Key(seed: 2))
            return Outline.of(Picture(sheet, vignette: vignette).elements)

        case .group: return kept(Watercolor.Group { strokes })
        case .faded: return kept(Watercolor.Faded(strokes, shown: 0.5))
        case .placed: return kept(strokes.placed(by: .translation(x: 1, y: 2)))
        case .reused: return kept(Watercolor.Strokes { sheet in sheet.reuse(Lines()) })
        case .nested: return kept(Watercolor.Strokes { sheet in sheet.plane(.translation(x: 1, y: 2)) { strokes.paint(on: &$0) } })
        case .single: return Outline.of(painted { $0.plane(still) { stroke(&$0, 10) } })

        case .interrupted:
            return kept(Watercolor.Strokes { sheet in sheet.ink.append(.falloff(.white, center: square[0], radius: 1)) })

        case .lasting:
            return Outline.of(
                painted { sheet in
                    sheet.cutout(square, sampling: .linear)
                    sheet.plane(still, lasting: 0.5) { sheet in
                        stroke(&sheet, 10)
                        sheet.line([point(0, 20), point(9, 20)], weight: .faint)
                        sheet.cutout(square, sampling: .linear)
                    }
                }
            )

        case .spreading: return soaked(1.3)
        case .open: return soaked(1.8)
        case .draining: return soaked(4.3)
        case .`soaked light`: return Outline.of(wet(1.8).soaked([.falloff(.white, center: square[0], radius: 1)], tone: .light))
        }
    }

    struct Lines: Watercolor.Painting, Hashable {
        func paint(on sheet: inout Watercolor.Sheet) { strokes.paint(on: &sheet) }
    }

    static func kept(_ painting: some Watercolor.Painting) -> String {
        var sheet = `Painting Tests`.sheet
        sheet.kept = 1
        for y in [10.0, 20] { stroke(&sheet, y) }
        painting.paint(on: &sheet)
        for y in [80.0, 90] { stroke(&sheet, y) }
        sheet.settle()
        return Outline.of(sheet)
    }

    static func soaked(_ clock: Rational) -> String {
        Outline.of(wet(clock).soaked([.falloff(.white, center: square[0], radius: 1)]))
    }

    @Test(arguments: Form.allCases)
    func `each form leaves exactly these elements`(form: Form) {
        #expect(Self.outline(form) == Self.expected[form])
    }
}
