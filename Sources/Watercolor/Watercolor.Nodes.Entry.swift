import Picture
import Rational
import Threefry

extension Watercolor.Nodes {

    struct Entry: Sendable, Hashable {
        var seed: Threefry.Key
        var chance: Threefry.Generator
        var at: Rational
        var gap: Rational
        var speed: Double
        var timed: Bool
        var texture: Double
        var kept: Double?
        var paper: Watercolor.Paper
    }
}
