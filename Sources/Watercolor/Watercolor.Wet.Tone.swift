extension Watercolor.Wet {

    /// Whether a soaked element carries multiply pigment (with wet tide rings) or plain light/mask opacity.
    public enum Tone: Sendable, Hashable {
        case pigment
        case light
    }
}
