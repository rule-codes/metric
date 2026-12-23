extension Metric {

    public protocol Counter: Sendable {

        func increment(by amount: UInt64)

        func reset()
    }
}

extension Metric.Counter {

    @inlinable
    public func increment() {
        increment(by: 1)
    }
}
