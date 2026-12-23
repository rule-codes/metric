public import Metric

extension Metric {

    public enum Laws {}
}

extension Metric.Laws {

    public static func growth(_ sink: some Metric.Sink, count: (Metric.Identity) -> UInt64?) -> Bool {
        let identity: Metric.Identity = "laws.growth"
        let counter = sink.counter(identity)
        counter.increment()
        counter.increment(by: 0)
        counter.increment(by: 41)
        let grown = count(identity)
        counter.reset()
        let reset = count(identity)
        counter.increment(by: 2)
        return grown == 42 && reset == 0 && count(identity) == 2
    }

    public static func greatest(_ sink: some Metric.Sink, count: (Metric.Identity) -> UInt64?) -> Bool {
        let identity: Metric.Identity = "laws.greatest"
        let counter = sink.counter(identity)
        counter.increment(by: .max)
        guard let greatest = count(identity), greatest > 0 else { return false }
        counter.increment()
        let kept = count(identity)
        counter.increment(by: .max)
        return kept == greatest && count(identity) == greatest
    }

    public static func identity(_ sink: some Metric.Sink, count: (Metric.Identity) -> UInt64?) -> Bool {
        let method = Metric.Label(name: "method", value: "GET")
        let status = Metric.Label(name: "status", value: "200")
        let identities = [
            Metric.Identity(name: "laws.identity"),
            Metric.Identity(name: "laws.identity", labels: [method]),
            Metric.Identity(name: "laws.identity", labels: [Metric.Label(name: "method", value: "PUT")]),
            Metric.Identity(name: "laws.identity", labels: [method, status]),
            Metric.Identity(name: "laws.identity", labels: [status, method]),
            Metric.Identity(name: "laws.identity.other", labels: [method]),
        ]
        let amounts = identities.indices.map { UInt64(1) << UInt64($0) }
        for _ in 0..<2 {
            for (identity, amount) in zip(identities, amounts) {
                sink.counter(identity).increment(by: amount)
            }
        }
        return zip(identities, amounts).allSatisfy { identity, amount in count(identity) == 2 * amount }
    }

    public static func contention(_ sink: some Metric.Sink, count: (Metric.Identity) -> UInt64?) async -> Bool {
        let identity: Metric.Identity = "laws.contention"
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<8 {
                group.addTask {
                    let counter = sink.counter(identity)
                    for _ in 0..<1_000 { counter.increment() }
                }
            }
        }
        return count(identity) == 8_000
    }

    public static func release(_ sink: some Metric.Sink, count: (Metric.Identity) -> UInt64?) -> Bool {
        let identity: Metric.Identity = "laws.release"
        let other = Metric.Identity(name: "laws.release", labels: [Metric.Label(name: "method", value: "GET")])
        sink.release(.counter, identity)
        let released = sink.counter(identity)
        released.increment(by: 5)
        sink.counter(other).increment(by: 3)
        sink.release(.counter, identity)
        sink.release(.counter, identity)
        released.increment(by: 7)
        let forgotten = count(identity) == nil
        let made = sink.counter(identity)
        let fresh = count(identity) ?? 0
        made.increment(by: 2)
        released.increment(by: 11)
        return forgotten && fresh == 0 && count(identity) == 2 && count(other) == 3
    }

    public static func level(_ sink: some Metric.Sink, level: (Metric.Identity) -> Double?) -> Bool {
        let identity: Metric.Identity = "laws.level"
        let gauge = sink.gauge(identity)
        gauge.set(to: 10)
        gauge.move(by: 2.5)
        gauge.move(by: -20)
        let moved = level(identity)
        sink.gauge(identity).set(to: 3)
        return moved == -7.5 && level(identity) == 3
    }

    public static func distribution(_ sink: some Metric.Sink, taken: (Metric.Identity) -> Int?) -> Bool {
        let identity: Metric.Identity = "laws.distribution"
        let distribution = sink.distribution(identity)
        for value in [1, 1, -2.5, 0] { distribution.take(value) }
        sink.distribution(identity).take(1)
        return taken(identity) == 5
    }

    public static func timer(_ sink: some Metric.Sink, taken: (Metric.Identity) -> Int?) -> Bool {
        let identity: Metric.Identity = "laws.timer"
        let timer = sink.timer(identity)
        for duration in [Duration.zero, .nanoseconds(1), .seconds(3_600)] { timer.take(duration) }
        sink.timer(identity).take(.nanoseconds(1))
        return taken(identity) == 4
    }
}
