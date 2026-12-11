import Cache
import Cardinal
import Picture

extension Watercolor {

    public final class Nodes {
        var paintings = __CacheTraces<Key, Fragment>(capacity: 8192, variants: 6)
        var washes = __CacheTraces<Watercolor.Wash, Picture.Element?>(capacity: 16384)
        var paths = __CacheTraces<Watercolor.Stroke, Watercolor.Stroke.Path>(capacity: 16384)
        var pieces = __CacheTraces<Int, [Watercolor.Stroke.Piece]>(capacity: 16384)
        var runs = __CacheTraces<Run, Picture.Element>(capacity: 16384)
        var sheets = __CacheTraces<Sheet, Picture.Element>(capacity: 1024)

        public init() {}
    }
}

extension Watercolor.Nodes {
    public var counted: (found: Int, made: Int) {
        let counted = paintings.counted
        return (Int(clamping: counted.found), Int(clamping: counted.made))
    }
}

extension Watercolor.Nodes {
    func path(of stroke: Watercolor.Stroke) -> (path: Watercolor.Stroke.Path, number: Int) {
        let found = paths.value(for: stroke) { stroke.laid }
        return (found.value, found.number)
    }

    func pieces(of stroke: Watercolor.Stroke, along path: Watercolor.Stroke.Path, number: Int) -> [Watercolor.Stroke.Piece] {
        pieces.value(for: number) { stroke.whole(along: path) }.value
    }
}
