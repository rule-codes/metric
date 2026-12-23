internal import Lock_Test_Support
public import Metric

extension Metric.Memory {

    public final class Timer: Sendable {

        // SAFETY: a metric takes its values synchronously, on any thread, so no actor can own the value.
        let durations = Lock<[Duration]>([])

        init() {}
    }
}

extension Metric.Memory.Timer: Metric.Timer {

    public func take(_ duration: Duration) {
        durations.withLock { $0.append(duration) }
    }
}
