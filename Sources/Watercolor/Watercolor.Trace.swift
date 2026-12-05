extension Watercolor {

    /// What one painting asked of the frame while it painted: the pen, line by line, and whatever else its sheet
    /// was asked for. The sheet that paints holds it, and no other.
    public final class Trace {
        var pen: [Watercolor.Pen.Asked] = []
        var others: [@Sendable () -> Bool] = []

        init() {}
    }
}

extension Watercolor.Trace {
    /// Records `question` as asked by the painting this trace follows.
    public func note(_ question: some Watercolor.Question) {
        others.append { question.holds }
    }

    /// Takes over what a painting inside this one asked.
    func absorb(_ pen: [Watercolor.Pen.Asked], _ others: [@Sendable () -> Bool]) {
        self.pen += pen
        self.others += others
    }
}
