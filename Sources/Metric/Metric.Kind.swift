extension Metric {

    public enum Kind: Sendable, Hashable, CaseIterable {
        case counter
        case gauge
        case distribution
        case timer
    }
}
