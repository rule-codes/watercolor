extension Watercolor {

    public final class Trace {
        var pen: [Watercolor.Pen.Asked] = []
        var others: [@Sendable () -> Bool] = []

        init() {}
    }
}

extension Watercolor.Trace {
    public func note(_ question: some Watercolor.Question) {
        others.append { question.holds }
    }

    func absorb(_ pen: [Watercolor.Pen.Asked], _ others: [@Sendable () -> Bool]) {
        self.pen += pen
        self.others += others
    }
}
