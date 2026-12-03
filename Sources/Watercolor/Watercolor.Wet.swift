public import Easing
import Numeric
public import Ordinal
public import Picture
public import Rational
public import Threefry

extension Watercolor {

    /// A timed set of spreading wet-on-wet pigment drops and their wet-edge tide masks.
    public struct Wet: Sendable, Hashable {
        public var drops: [Drop]
        public var seed: Threefry.Key
        /// The current animation clock, or `nil` when every drop has settled dry.
        public var clock: Rational?

        public init(_ drops: [Drop], seed: Threefry.Key, clock: Rational?) {
            self.drops = drops
            self.seed = seed
            self.clock = clock
        }
    }
}

extension Watercolor.Wet {
    public static let reach = 1.8
    public static let harmonics = 12
    public static let held = 1.3
    public static let soak = Easing<Double>.bezier(0.1, 0.55, 0.35, 1)
    /// How a drop draws back as it sinks: slowly at first, and still drawing back as it goes, so that it is gone
    /// when its draining ends and not long before.
    public static let ebb = Easing<Double>.bezier(0.4, 0, 0.8, 0.75)

    /// Progress of `drop` spreading outward, in `0...1`.
    public func spread(_ drop: Drop) -> Double {
        guard let clock else { return 1 }
        guard let start = drop.start else { return 0 }
        return Easing<Double>.clamped(Double(clock - start) / Double(drop.span))
    }

    /// Progress of `drop` draining back into the paper, in `0...1`.
    public func sunk(_ drop: Drop) -> Double {
        guard let clock, let sink = drop.sink else { return 0 }
        return Easing<Double>.clamped(Double(clock - sink) / Double(drop.drain))
    }

    /// Current normalized radius multiplier of `drop`.
    public func radius(_ drop: Drop) -> Double {
        let growth = spread(drop)
        guard growth > 0 else { return 0 }
        let grown = Self.soak.progress(growth, 1) * Self.reach
        let receding = sunk(drop)
        guard receding > 0 else { return grown }
        return Swift.min(grown, Self.held * (1 - Self.ebb.progress(receding, 1)))
    }

    /// Whether every drop has finished spreading and has not begun draining.
    public var dry: Bool {
        drops.allSatisfy { spread($0) >= 1 && sunk($0) <= 0 }
    }

    /// Whether no drop currently has positive radius.
    public var untouched: Bool {
        drops.allSatisfy { radius($0) <= 0 }
    }

    /// The drops as `Picture.Reveal` sees them: seeds grown to their radius now, their edges drifted to the clock.
    public var reveal: Picture.Reveal {
        Picture.Reveal(
            drops.map { Picture.Reveal.Seed($0.center, rx: $0.rx, ry: $0.ry, size: radius($0)) },
            key: seed,
            time: clock.map { Double($0) } ?? 0,
            harmonics: Cardinal(UInt(Self.harmonics))
        )
    }

    /// The rough outline of the drop at `index`, optionally inset radially, by `Picture.Reveal.outline`.
    public func outline(_ drop: Drop, index: Ordinal, inset: Double = 0) -> [Picture.Plane.Point<2>] {
        reveal.outline(index, inset: inset)
    }

    /// Intensity of the wet pigment tide ring around `drop`, in `0...1`.
    public func tide(_ drop: Drop) -> Double {
        let receding = sunk(drop)
        if receding > 0 {
            if receding >= 1 { return 0 }
            let rise = Easing<Double>.smoothstep(from: 0, to: 0.12, at: receding)
            let fade = 1 - Easing<Double>.smoothstep(from: 0.75, to: 1, at: receding)
            return rise * fade
        }
        let growth = spread(drop)
        return growth <= 0 ? 0 : 1 - Easing<Double>.smoothstep(from: 0.45, to: 0.9, at: growth)
    }

    /// How much shows of what no drop reaches, in `0...1`: it comes as the drops dry and goes as they begin to
    /// drain, so that a wash wider than its drops is neither whole nor gone at once.
    public var open: Double {
        drops.map { drop in
            Easing<Double>.smoothstep(from: 0.5, to: 1, at: spread(drop))
                * (1 - Easing<Double>.smoothstep(from: 0, to: 0.5, at: sunk(drop)))
        }.min() ?? 0
    }

    /// Mask covering the union of currently spread drops, or with destination-out all but it.
    public func mask(_ covering: W3C.Compositing.Operator = .destinationIn) -> Picture.Element {
        reveal.mask(covering)
    }

    /// Destination-in mask highlighting the wet tide edges where drops meet dry paper.
    public func front() -> Picture.Element {
        reveal.front(drops.map(tide))
    }

    /// Applies the wet mask (and wet tide rings when `tone == .pigment`) to `fresh`.
    public func soaked(_ fresh: [Picture.Element], tone: Tone = .pigment) -> [Picture.Element] {
        guard !dry else { return fresh }
        guard !untouched else { return [] }
        let blend: W3C.Compositing.BlendMode = tone == .pigment ? .multiply : .normal
        var output: [Picture.Element] = [
            .layer(Picture.Layer(Picture(fresh + [mask()]), blend: blend))
        ]
        if open > 0 {
            output.append(.layer(Picture.Layer(Picture(fresh + [mask(.destinationOut)]), opacity: Float(open), blend: blend)))
        }
        if tone == .pigment, drops.contains(where: { tide($0) > 0 }) {
            output.append(
                .layer(Picture.Layer(Picture(fresh + [front()]), opacity: 0.6, blend: .multiply))
            )
        }
        return output
    }

    /// Returns a copy of this wet state delayed by `delay` seconds.
    public func behind(by delay: Rational) -> Self {
        Self(drops, seed: seed, clock: clock.map { $0 - delay })
    }
}
