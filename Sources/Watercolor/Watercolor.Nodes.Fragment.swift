import Picture
import Rational
import Threefry

extension Watercolor.Nodes {

    /// What a painting made: the marks it added to each pass, the sheet's state as it left it, and what it asked
    /// of the frame with the answers it got.
    final class Fragment: Sendable {
        let back: [Picture.Element]
        let lifts: [Picture.Element]
        let reserves: [Picture.Element]
        let front: [Picture.Element]
        let lights: [Picture.Element]
        let glows: [Picture.Element]
        let ink: [Picture.Element]
        let faint: [Picture.Element]
        let cuts: [Picture.Element]
        let seed: Threefry.Key
        let chance: Threefry.Generator
        let pen: Watercolor.Pen
        let asked: [Watercolor.Pen.Asked]
        /// Whether the frame in scope answers each other question the painting asked as its own frame did.
        let others: [@Sendable () -> Bool]
        /// The clock from which every line is drawn whole, where each was when it was painted.
        let whole: Rational?
        /// The clock up to which no line is begun, where none was when it was painted.
        let unbegun: Rational?

        init(_ sheet: Watercolor.Sheet, from marks: Marks, asked: [Watercolor.Pen.Asked], others: [@Sendable () -> Bool]) {
            self.back = Array(sheet.back[marks.back...])
            self.lifts = Array(sheet.lifts[marks.lifts...])
            self.reserves = Array(sheet.reserves[marks.reserves...])
            self.front = Array(sheet.front[marks.front...])
            self.lights = Array(sheet.lights[marks.lights...])
            self.glows = Array(sheet.glows[marks.glows...])
            self.ink = Array(sheet.ink[marks.ink...])
            self.faint = Array(sheet.faint[marks.faint...])
            self.cuts = Array(sheet.cuts[marks.cuts...])
            self.seed = sheet.seed
            self.chance = sheet.chance
            self.pen = sheet.pen
            self.asked = asked
            self.others = others
            self.whole = asked.allSatisfy { $0.answer == 1 } ? asked.map { $0.start + $0.span }.max() : nil
            self.unbegun = asked.allSatisfy { $0.answer == 0 } ? asked.map(\.start).min() : nil
        }
    }
}

extension Watercolor.Nodes.Fragment {

    /// Whether a frame at the pen's `clock` answers everything the painting asked as the frame it was painted on did.
    func holds(at clock: Rational?) -> Bool {
        if let clock {
            let quick = whole.map { clock >= $0 } ?? false || unbegun.map { clock <= $0 } ?? false
            guard quick || asked.allSatisfy({ $0.holds(at: clock) }) else { return false }
        } else {
            guard asked.isEmpty else { return false }
        }
        return others.allSatisfy { $0() }
    }
}
