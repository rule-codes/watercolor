extension Watercolor.Nodes {

    struct Marks: Sendable, Hashable {
        var back: Int
        var lifts: Int
        var reserves: Int
        var front: Int
        var lights: Int
        var glows: Int
        var ink: Int
        var faint: Int
        var cuts: Int

        init(_ sheet: Watercolor.Sheet) {
            back = sheet.back.count
            lifts = sheet.lifts.count
            reserves = sheet.reserves.count
            front = sheet.front.count
            lights = sheet.lights.count
            glows = sheet.glows.count
            ink = sheet.ink.count
            faint = sheet.faint.count
            cuts = sheet.cuts.count
        }
    }
}

extension Watercolor.Nodes.Marks {
    func within(_ later: Self) -> Bool {
        back <= later.back && lifts <= later.lifts && reserves <= later.reserves && front <= later.front && lights <= later.lights
            && glows <= later.glows && ink <= later.ink && faint <= later.faint && cuts <= later.cuts
    }
}
