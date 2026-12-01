extension Watercolor.Nodes {
    /// A painting and the state of the sheet it was painted on.
    struct Key: Hashable {
        let painted: Painted
        let entry: Entry
    }
}
