internal import Lock_Test_Support
public import Metric

extension Metric.Memory {

    public final class Distribution: Sendable {

        // SAFETY: a metric takes its values synchronously, on any thread, so no actor can own the value.
        let values = Lock<[Double]>([])

        init() {}
    }
}

extension Metric.Memory.Distribution: Metric.Distribution {

    public func take(_ value: Double) {
        values.withLock { $0.append(value) }
    }
}
