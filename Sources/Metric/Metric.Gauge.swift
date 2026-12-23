extension Metric {

    public protocol Gauge: Sendable {

        func set(to value: Double)

        func move(by amount: Double)
    }
}
