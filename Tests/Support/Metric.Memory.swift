internal import Lock_Test_Support
public import Metric

extension Metric {

    public final class Memory: Sendable {

        // SAFETY: a sink makes and releases metrics synchronously, on any thread, so no actor can own the table.
        private let counters = Lock<[Identity: Counter]>([:])

        // SAFETY: a sink makes and releases metrics synchronously, on any thread, so no actor can own the table.
        private let gauges = Lock<[Identity: Gauge]>([:])

        // SAFETY: a sink makes and releases metrics synchronously, on any thread, so no actor can own the table.
        private let distributions = Lock<[Identity: Distribution]>([:])

        // SAFETY: a sink makes and releases metrics synchronously, on any thread, so no actor can own the table.
        private let timers = Lock<[Identity: Timer]>([:])

        public init() {}
    }
}

extension Metric.Memory {

    public func count(_ identity: Metric.Identity) -> UInt64? {
        counters.withLock { $0[identity] }?.total.withLock { $0 }
    }

    public func level(_ identity: Metric.Identity) -> Double? {
        gauges.withLock { $0[identity] }?.level.withLock { $0 }
    }

    public func values(_ identity: Metric.Identity) -> [Double]? {
        distributions.withLock { $0[identity] }?.values.withLock { $0 }
    }

    public func durations(_ identity: Metric.Identity) -> [Duration]? {
        timers.withLock { $0[identity] }?.durations.withLock { $0 }
    }
}

extension Metric.Memory: Metric.Sink {

    public func counter(_ identity: Metric.Identity) -> Counter {
        counters.withLock { table in
            let kept = table[identity, default: Counter()]
            table[identity] = kept
            return kept
        }
    }

    public func gauge(_ identity: Metric.Identity) -> Gauge {
        gauges.withLock { table in
            let kept = table[identity, default: Gauge()]
            table[identity] = kept
            return kept
        }
    }

    public func distribution(_ identity: Metric.Identity) -> Distribution {
        distributions.withLock { table in
            let kept = table[identity, default: Distribution()]
            table[identity] = kept
            return kept
        }
    }

    public func timer(_ identity: Metric.Identity) -> Timer {
        timers.withLock { table in
            let kept = table[identity, default: Timer()]
            table[identity] = kept
            return kept
        }
    }

    public func release(_ kind: Metric.Kind, _ identity: Metric.Identity) {
        switch kind {
        case .counter: counters.withLock { $0[identity] = nil }
        case .gauge: gauges.withLock { $0[identity] = nil }
        case .distribution: distributions.withLock { $0[identity] = nil }
        case .timer: timers.withLock { $0[identity] = nil }
        }
    }
}
