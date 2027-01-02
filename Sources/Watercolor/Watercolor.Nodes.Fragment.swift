import Picture
import Rational
import Threefry

extension Watercolor.Nodes {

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
        let others: [@Sendable () -> Bool]
        let whole: Rational?
        let unbegun: Rational?

        init?(_ sheet: Watercolor.Sheet, from marks: Marks, asked: [Watercolor.Pen.Asked], others: [@Sendable () -> Bool]) {
            guard marks.within(Marks(sheet)) else { return nil }
            self.back = Array(sheet.back.dropFirst(marks.back))
            self.lifts = Array(sheet.lifts.dropFirst(marks.lifts))
            self.reserves = Array(sheet.reserves.dropFirst(marks.reserves))
            self.front = Array(sheet.front.dropFirst(marks.front))
            self.lights = Array(sheet.lights.dropFirst(marks.lights))
            self.glows = Array(sheet.glows.dropFirst(marks.glows))
            self.ink = Array(sheet.ink.dropFirst(marks.ink))
            self.faint = Array(sheet.faint.dropFirst(marks.faint))
            self.cuts = Array(sheet.cuts.dropFirst(marks.cuts))
            self.seed = sheet.seed
            self.chance = sheet.chance
            self.pen = sheet.pen
            self.asked = asked
            self.others = others
            self.whole = asked.allSatisfy { $0.answer == 1 } ? asked.lazy.map { $0.start + $0.span }.max() : nil
            self.unbegun = asked.allSatisfy { $0.answer == 0 } ? asked.lazy.map({ $0.start }).min() : nil
        }
    }
}

extension Watercolor.Nodes.Fragment {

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
