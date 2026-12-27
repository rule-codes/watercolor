package import Threefry

extension Threefry.Generator {
    package mutating func value(between first: Double, and second: Double) -> Double {
        first + (second - first) * unit()
    }

    package mutating func index(below count: Int) -> Int {
        Int(clamping: next().multipliedFullWidth(by: UInt64(clamping: Swift.max(1, count))).high)
    }
}
