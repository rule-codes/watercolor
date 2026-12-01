import Easing
import Rational

extension Watercolor.Pen {

    /// How much of a line the pen had drawn, as a painting asked it: the line's start and span on the pen's
    /// clock, and the answer.
    struct Asked: Sendable, Hashable {
        var start: Rational
        var span: Rational
        var answer: Double
    }
}

extension Watercolor.Pen.Asked {
    /// Whether the pen answers the same at `clock`.
    func holds(at clock: Rational) -> Bool {
        Easing<Double>.stroke.evaluated(at: Double(clock - start), from: 0, over: Double(span)) == answer
    }
}
