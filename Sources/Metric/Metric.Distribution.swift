extension Metric {

    public protocol Distribution: Sendable {

        func take(_ value: Double)
    }
}
