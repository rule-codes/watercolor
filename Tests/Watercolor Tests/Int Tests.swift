import Testing
import Watercolor

@Suite
struct `Int Tests` {
    @Test
    func `a portion of a count is whole, and at least nothing and at most all of it`() {
        #expect([0.05, 0.1, 0.99, 1, 2, -0.5, -3, .nan, .infinity].map { 10.portion($0) } == [0, 1, 9, 10, 10, 0, 0, 0, 10])
        #expect(Int.max.portion(1) == Int.max)
        #expect(0.portion(0.5) == 0)
    }
}
