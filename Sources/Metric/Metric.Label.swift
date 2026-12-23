extension Metric {

    public struct Label: Sendable, Hashable {

        public let name: Swift::String

        public let value: Swift::String

        @inlinable
        public init(name: Swift::String, value: Swift::String) {
            self.name = name
            self.value = value
        }
    }
}
