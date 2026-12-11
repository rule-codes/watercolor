public import Easing
import Numeric
public import Ordinal
public import Picture
public import Rational
public import Threefry

extension Watercolor {

    public struct Wet: Sendable, Hashable {
        public var drops: [Drop]
        public var seed: Threefry.Key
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
    public static let ebb = Easing<Double>.bezier(0.4, 0, 0.8, 0.75)

    public func spread(_ drop: Drop) -> Double {
        guard let clock else { return 1 }
        guard let start = drop.start else { return 0 }
        return Easing<Double>.clamped(Double(clock - start) / Double(drop.span))
    }

    public func sunk(_ drop: Drop) -> Double {
        guard let clock, let sink = drop.sink else { return 0 }
        return Easing<Double>.clamped(Double(clock - sink) / Double(drop.drain))
    }

    public func radius(_ drop: Drop) -> Double {
        let growth = spread(drop)
        guard growth > 0 else { return 0 }
        let grown = Self.soak.progress(growth, 1) * Self.reach
        let receding = sunk(drop)
        guard receding > 0 else { return grown }
        return Swift.min(grown, Self.held * (1 - Self.ebb.progress(receding, 1)))
    }

    public var dry: Bool {
        drops.allSatisfy { spread($0) >= 1 && sunk($0) <= 0 }
    }

    public var untouched: Bool {
        drops.allSatisfy { radius($0) <= 0 }
    }

    public var reveal: Picture.Reveal {
        Picture.Reveal(
            drops.map { Picture.Reveal.Seed($0.center, rx: $0.rx, ry: $0.ry, size: radius($0)) },
            key: seed,
            time: clock.map { Double($0) } ?? 0,
            harmonics: Cardinal(UInt(Self.harmonics))
        )
    }

    public func outline(_ drop: Drop, index: Ordinal, inset: Double = 0) -> [Picture.Plane.Point<2>] {
        reveal.outline(index, inset: inset)
    }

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

    public var open: Double {
        drops.map { drop in
            Easing<Double>.smoothstep(from: 0.5, to: 1, at: spread(drop))
                * (1 - Easing<Double>.smoothstep(from: 0, to: 0.5, at: sunk(drop)))
        }.min() ?? 0
    }

    public func mask(_ covering: W3C.Compositing.Operator = .destinationIn) -> Picture.Element {
        reveal.mask(covering)
    }

    public func front() -> Picture.Element {
        reveal.front(drops.map(tide))
    }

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

    public func behind(by delay: Rational) -> Self {
        Self(drops, seed: seed, clock: clock.map { $0 - delay })
    }
}
