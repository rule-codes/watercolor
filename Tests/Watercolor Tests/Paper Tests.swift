import Cardinal
import Picture
import Picture_CPU
import Raster
import Testing
import Threefry
import Watercolor

@Suite
struct `Paper Tests` {
    static let (width, height) = (480, 320)

    static let paper = Watercolor.Paper(
        width: Double(width),
        height: Double(height),
        medium: Watercolor.Medium(paper: Picture.Color(hex: 0xFFFFFF), ink: Picture.Color(hex: 0x000000), glow: [])
    )

    static let vignette = Watercolor.Vignette(center: Picture.Plane.Point<2>([240, 160]), rx: 150, ry: 100, seed: Threefry.Key(seed: 5))

    /// A flat wash over the whole sheet and beyond, without edge, blots or grain of its own, cut by the vignette
    /// and drawn: how light each pixel is, row by row.
    static func drawn() throws -> [[Double]] {
        var sheet = Watercolor.Sheet(seed: Threefry.Key(seed: 1), paper: paper)
        let around = [(-60.0, -60.0), (540, -60), (540, 380), (-60, 380)].map { Picture.Plane.Point<2>([$0.0, $0.1]) }
        sheet.wash(around, Picture.Color(hex: 0x336699), 0.6, offset: 0, rag: 0, pool: 0, blur: 0, sampling: .linear, blots: 0, granulate: 0)
        var raster = Raster<Picture.Pixel>(width: Cardinal(UInt(width)), height: Cardinal(UInt(height)), repeating: Picture.Color(hex: 0xFFFFFF).pixel)
        try Picture.Renderer.cpu.render(Picture(sheet, vignette: vignette), into: &raster)
        let light = raster.pixels.map { pixel in
            let colour = Picture.Color(pixel)
            return (Double(colour.red) + Double(colour.green) + Double(colour.blue)) / 3
        }
        return (0..<height).map { Array(light[($0 * width)..<(($0 + 1) * width)]) }
    }

    /// The mean of a block of pixels and how far they lie from it.
    static func spread(_ rows: [[Double]], x: Range<Int>, y: Range<Int>) -> (mean: Double, deviation: Double) {
        let values = y.flatMap { row in x.map { rows[row][$0] } }
        let mean = values.reduce(0, +) / Double(values.count)
        return (mean, (values.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(values.count)).squareRoot())
    }

    @Test
    func `a wash cut by the vignette is darkest just inside its edge, and the paper beyond is bare`() throws {
        let rows = try Self.drawn()
        let middle = Self.spread(rows, x: 230..<250, y: 150..<170).mean
        // Along the middle rows, from the middle to the right: the mean of each column of five pixels.
        let across = (240..<Self.width).map { x in Self.spread(rows, x: x..<(x + 1), y: 158..<163).mean }
        let darkest = try #require(across.indices.min { across[$0] < across[$1] })
        #expect(across[darkest] < middle - 0.04)
        // The pool lies at the edge: a little way past the darkest column the wash has ended.
        let after = try #require(across[darkest...].firstIndex { $0 > 0.9 })
        #expect(after - darkest < 30)
        #expect(Self.spread(rows, x: 0..<20, y: 0..<20).mean > 0.93)
    }

    @Test
    func `the grain is stronger where pigment lies than on bare paper`() throws {
        let rows = try Self.drawn()
        let pigment = Self.spread(rows, x: 225..<255, y: 145..<175)
        let bare = Self.spread(rows, x: 0..<30, y: 0..<30)
        #expect(bare.deviation > 0)
        #expect(pigment.deviation > 1.5 * bare.deviation)
    }

    @Test
    func `pigment settles in the paper's own cells, each grain stronger than on bare paper`() {
        let bare = Watercolor.Paper.bare
        let settled = Watercolor.Paper.settled
        #expect(bare.count == settled.count)
        for (one, other) in zip(bare, settled) {
            guard case .grain(let paper) = one, case .grain(let pigment) = other else {
                Issue.record("a grain of the paper is no grain")
                continue
            }
            #expect(paper.seed == pigment.seed && paper.size == pigment.size)
            #expect(pigment.amount > paper.amount)
        }
    }

    @Test
    func `a dark or a blue pigment gathers into grains more readily than a light or a yellow one`() {
        let settling = Watercolor.Wash.settling
        #expect(settling(Picture.Color(hex: 0x9DB4C8)) > settling(Picture.Color(hex: 0xE9CF98)))
        #expect(settling(Picture.Color(hex: 0x5E544C)) > settling(Picture.Color(hex: 0xD9C7A2)))
        #expect(settling(Picture.Color(hex: 0xFFFFFF)) > 0)
        #expect(settling(Picture.Color(hex: 0x2B3040)) < settling(Picture.Color(hex: 0x7E93AA)))
        #expect(settling(Picture.Color(hex: 0x000000)) > 0)
    }
}

extension `Paper Tests` {
    @Test
    func `a wash laid soft keeps a tide line at its edge, fainter the softer it was laid, and none without a pool`() {
        let tide = Watercolor.Wash.tide
        #expect(tide(0.5, 1.2) > tide(0.5, 2.4))
        #expect(tide(0.5, 2.4) > 0)
        #expect(tide(0.5, 3) == 0)
        #expect(tide(0, 1.2) == 0)
        #expect(tide(1, 0.6) == 0)
    }
}
