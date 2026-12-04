import Easing
public import Rational

extension Watercolor {

    /// Progressive ink-pen timing along a sequence of strokes.
    public struct Pen: Sendable, Hashable {
        /// The current animation clock, or `nil` when every stroke is fully drawn.
        public var clock: Rational?
        public var at: Rational = .zero
        public var gap: Rational = 0.04
        public var speed: Double = 1300

        public init(clock: Rational? = nil) {
            self.clock = clock
        }
    }
}

extension Watercolor.Pen {

    /// Advances the pen cursor by `gap` and returns the drawn fraction in `0...1` for a stroke of `length`.
    public mutating func drawn(_ length: Double) -> Double {
        let start = at
        at += gap
        guard let clock else { return 1 }
        return Easing<Double>.stroke.evaluated(at: Double(clock - start), from: 0, over: Double(span(length)))
    }

    /// How long the pen takes over a stroke of `length`, in seconds.
    func span(_ length: Double) -> Rational {
        var seconds: Rational = 0.9
        do throws(Rational.Error) {
            seconds = try Rational(exactly: length / speed).rounded(denominator: 1000)
        } catch {}
        return Swift.min(Swift.max(seconds, 0.14), 0.9)
    }
}

extension Watercolor.Pen {

    /// A pen of its own pause and speed, with every stroke drawn.
    public init(gap: Rational, speed: Double = 1300) {
        self.init()
        self.gap = gap
        self.speed = speed
    }

    /// A quick pen.
    public static var brisk: Self {
        Self(gap: 0.004, speed: 2400)
    }
}
