public import Watercolor

extension Watercolor {
    public enum Laws {}
}

extension Watercolor.Laws {
    public static func repeats(_ painting: some Watercolor.Painting, on sheet: Watercolor.Sheet) -> Bool {
        same(painted(painting, on: sheet), painted(painting, on: sheet))
    }

    public static func embodies(_ composition: some Watercolor.Composition, on sheet: Watercolor.Sheet) -> Bool {
        same(painted(composition, on: sheet), painted(composition.body, on: sheet))
    }

    public static func holds(_ question: some Watercolor.Question) -> Bool {
        question.holds
    }

    private static func painted(_ painting: some Watercolor.Painting, on sheet: Watercolor.Sheet) -> Watercolor.Sheet {
        var painted = sheet
        painted.nodes = Watercolor.Nodes()
        painting.paint(on: &painted)
        return painted
    }

    private static func same(_ one: Watercolor.Sheet, _ other: Watercolor.Sheet) -> Bool {
        one.back == other.back && one.lifts == other.lifts && one.reserves == other.reserves && one.front == other.front && one.lights == other.lights
            && one.glows == other.glows && one.ink == other.ink && one.faint == other.faint && one.cuts == other.cuts
            && one.seed == other.seed && one.chance == other.chance && one.pen == other.pen
    }
}
