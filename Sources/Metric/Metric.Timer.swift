extension Metric {

    public protocol Timer: Sendable {

        func take(_ duration: Duration)
    }
}
