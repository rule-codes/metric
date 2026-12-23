extension Metric {

    public struct Identity: Sendable, Hashable {

        public let name: Swift::String

        public let labels: [Label]

        @inlinable
        public init(name: Swift::String, labels: [Label] = []) {
            self.name = name
            self.labels = labels
        }
    }
}

extension Metric.Identity: ExpressibleByStringLiteral {

    @inlinable
    public init(stringLiteral value: Swift::String) {
        self.init(name: value)
    }
}
