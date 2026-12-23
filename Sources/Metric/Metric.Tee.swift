extension Metric {

    public struct Tee<each Part: Sendable>: Sendable {

        @usableFromInline
        let parts: (repeat each Part)

        @inlinable
        public init(_ part: repeat each Part) {
            parts = (repeat each part)
        }
    }
}

extension Metric.Tee: Metric.Counter where repeat each Part: Metric.Counter {

    @inlinable
    public func increment(by amount: UInt64) {
        repeat (each parts).increment(by: amount)
    }

    @inlinable
    public func reset() {
        repeat (each parts).reset()
    }
}

extension Metric.Tee: Metric.Gauge where repeat each Part: Metric.Gauge {

    @inlinable
    public func set(to value: Double) {
        repeat (each parts).set(to: value)
    }

    @inlinable
    public func move(by amount: Double) {
        repeat (each parts).move(by: amount)
    }
}

extension Metric.Tee: Metric.Distribution where repeat each Part: Metric.Distribution {

    @inlinable
    public func take(_ value: Double) {
        repeat (each parts).take(value)
    }
}

extension Metric.Tee: Metric.Timer where repeat each Part: Metric.Timer {

    @inlinable
    public func take(_ duration: Duration) {
        repeat (each parts).take(duration)
    }
}

extension Metric.Tee: Metric.Sink where repeat each Part: Metric.Sink {

    @inlinable
    public func counter(_ identity: Metric.Identity) -> Metric.Tee<repeat (each Part).Counter> {
        Metric.Tee<repeat (each Part).Counter>(repeat (each parts).counter(identity))
    }

    @inlinable
    public func gauge(_ identity: Metric.Identity) -> Metric.Tee<repeat (each Part).Gauge> {
        Metric.Tee<repeat (each Part).Gauge>(repeat (each parts).gauge(identity))
    }

    @inlinable
    public func distribution(_ identity: Metric.Identity) -> Metric.Tee<repeat (each Part).Distribution> {
        Metric.Tee<repeat (each Part).Distribution>(repeat (each parts).distribution(identity))
    }

    @inlinable
    public func timer(_ identity: Metric.Identity) -> Metric.Tee<repeat (each Part).Timer> {
        Metric.Tee<repeat (each Part).Timer>(repeat (each parts).timer(identity))
    }

    @inlinable
    public func release(_ kind: Metric.Kind, _ identity: Metric.Identity) {
        repeat (each parts).release(kind, identity)
    }
}
