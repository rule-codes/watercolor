import Testing
import Threefry
import Watercolor

@Suite
struct `Threefry.Generator Tests` {
    @Test
    func `a number drawn between two bounds is the one drawn in their range`() {
        var draws = Threefry.Generator(key: Threefry.Key(seed: 9))
        let largest = Double.greatestFiniteMagnitude
        var bounds: [(Double, Double)] = [(0, 0), (-1, 1), (0, largest), (0, largest.nextDown), (-largest / 2, largest / 2)]
        for _ in 0..<100 {
            let low = draws.value(in: -1000...1000)
            bounds.append((low, low + draws.value(in: 0...1000)))
        }
        for (low, high) in bounds {
            var one = draws
            var other = draws
            #expect(one.value(between: low, and: high) == other.value(in: low...high))
            #expect(one == other)
        }
    }

    @Test
    func `an index lies below its count, and is nought where there is none to choose`() {
        var draws = Threefry.Generator(key: Threefry.Key(seed: 9))
        for count in [1, 2, 7, 1000, Int.max] {
            var one = draws
            var other = draws
            #expect(one.index(below: count) == other.index(below: UInt64(count)).map { Int($0) })
            #expect(one == other)
            draws = one
        }
        #expect(draws.index(below: 0) == 0)
        #expect(draws.index(below: -4) == 0)
    }
}
