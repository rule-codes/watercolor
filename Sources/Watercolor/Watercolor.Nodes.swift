import Cache
import Cardinal
import Picture

extension Watercolor {

    /// What a film paints more than once, made once and found again by what it was made from: paintings by the
    /// painting, the sheet's state as it found it and its answers to what it asked of the frame, and washes,
    /// strokes, runs of strokes, masks and papers by their own values. Frames painted one after another and out of
    /// order share one: it is plain and not `Sendable`, and whoever makes the pictures owns it, as
    /// `Picture.Kept` does for those an owner makes.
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
    /// How often a painting was found and how often one was painted.
    public var counted: (found: Int, made: Int) {
        let counted = paintings.counted
        return (Int(clamping: counted.found), Int(clamping: counted.made))
    }
}

extension Watercolor.Nodes {
    /// A stroke's path, and the number it is known by while it is kept.
    func path(of stroke: Watercolor.Stroke) -> (path: Watercolor.Stroke.Path, number: Int) {
        let found = paths.value(for: stroke) { stroke.laid }
        return (found.value, found.number)
    }

    /// The pieces of a stroke drawn whole along its path, under its number.
    func pieces(of stroke: Watercolor.Stroke, along path: Watercolor.Stroke.Path, number: Int) -> [Watercolor.Stroke.Piece] {
        pieces.value(for: number) { stroke.whole(along: path) }.value
    }
}
