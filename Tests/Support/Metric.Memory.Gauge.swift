internal import Lock_Test_Support
public import Metric

extension Metric.Memory {

    public final class Gauge: Sendable {

        // SAFETY: a metric takes its values synchronously, on any thread, so no actor can own the value.
        let level = Lock<Double>(0)

        init() {}
    }
}

extension Metric.Memory.Gauge: Metric.Gauge {

    public func set(to value: Double) {
        level.withLock { $0 = value }
    }

    public func move(by amount: Double) {
        level.withLock { $0 += amount }
    }
}
