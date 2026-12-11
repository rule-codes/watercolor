import Easing
import Rational

extension Watercolor.Pen {

    struct Asked: Sendable, Hashable {
        var start: Rational
        var span: Rational
        var answer: Double
    }
}

extension Watercolor.Pen.Asked {
    func holds(at clock: Rational) -> Bool {
        Easing<Double>.stroke.evaluated(at: Double(clock - start), from: 0, over: Double(span)) == answer
    }
}
