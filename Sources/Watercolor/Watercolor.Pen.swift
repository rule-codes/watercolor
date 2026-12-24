import Easing
public import Rational

extension Watercolor {

    public struct Pen: Sendable, Hashable {
        public var clock: Rational?
        public var at: Rational = Self.start
        public var gap: Rational = Self.step
        public var speed: Double = 1300

        public init(clock: Rational? = nil) {
            self.clock = clock
        }
    }
}

extension Watercolor.Pen {
    fileprivate static let start: Rational = .zero
    fileprivate static let step: Rational = 0.04
    fileprivate static let longest: Rational = 0.9
    fileprivate static let shortest: Rational = 0.14
}

extension Watercolor.Pen {

    public mutating func drawn(_ length: Double) -> Double {
        let start = at
        at += gap
        guard let clock else { return 1 }
        return Easing<Double>.stroke.evaluated(at: Double(clock - start), from: 0, over: Double(span(length)))
    }

    func span(_ length: Double) -> Rational {
        var seconds = Self.longest
        do throws(Rational.Error) {
            seconds = try Rational(exactly: length / speed).rounded(denominator: 1000)
        } catch {}
        return Swift.min(Swift.max(seconds, Self.shortest), Self.longest)
    }
}

extension Watercolor.Pen {

    public init(gap: Rational, speed: Double = 1300) {
        self.init()
        self.gap = gap
        self.speed = speed
    }

    public static let brisk = Self(gap: 0.004, speed: 2400)
}
