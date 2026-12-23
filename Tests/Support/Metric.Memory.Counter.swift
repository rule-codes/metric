internal import Lock_Test_Support
public import Metric

extension Metric.Memory {

    public final class Counter: Sendable {

        // SAFETY: a metric takes its values synchronously, on any thread, so no actor can own the value.
        let total = Lock<UInt64>(0)

        init() {}
    }
}

extension Metric.Memory.Counter: Metric.Counter {

    public func increment(by amount: UInt64) {
        total.withLock { total in
            let sum = total.addingReportingOverflow(amount)
            total = sum.overflow ? .max : sum.partialValue
        }
    }

    public func reset() {
        total.withLock { $0 = 0 }
    }
}
