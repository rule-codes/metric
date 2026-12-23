extension Metric {

    public protocol Sink: Sendable {

        associatedtype Counter: Metric.Counter

        associatedtype Gauge: Metric.Gauge

        associatedtype Distribution: Metric.Distribution

        associatedtype Timer: Metric.Timer

        func counter(_ identity: Identity) -> Counter

        func gauge(_ identity: Identity) -> Gauge

        func distribution(_ identity: Identity) -> Distribution

        func timer(_ identity: Identity) -> Timer

        func release(_ kind: Kind, _ identity: Identity)
    }
}
