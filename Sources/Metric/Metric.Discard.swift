extension Metric {

    public struct Discard {

        @inlinable
        public init() {}
    }
}

extension Metric.Discard: Metric.Counter {

    @inlinable
    public func increment(by amount: UInt64) {}

    @inlinable
    public func reset() {}
}

extension Metric.Discard: Metric.Gauge {

    @inlinable
    public func set(to value: Double) {}

    @inlinable
    public func move(by amount: Double) {}
}

extension Metric.Discard: Metric.Distribution {

    @inlinable
    public func take(_ value: Double) {}
}

extension Metric.Discard: Metric.Timer {

    @inlinable
    public func take(_ duration: Duration) {}
}

extension Metric.Discard: Metric.Sink {

    @inlinable
    public func counter(_ identity: Metric.Identity) -> Metric.Discard { self }

    @inlinable
    public func gauge(_ identity: Metric.Identity) -> Metric.Discard { self }

    @inlinable
    public func distribution(_ identity: Metric.Identity) -> Metric.Discard { self }

    @inlinable
    public func timer(_ identity: Metric.Identity) -> Metric.Discard { self }

    @inlinable
    public func release(_ kind: Metric.Kind, _ identity: Metric.Identity) {}
}

extension Metric.Discard: Swift.Equatable {}
extension Metric.Discard: Swift.Hashable {}
