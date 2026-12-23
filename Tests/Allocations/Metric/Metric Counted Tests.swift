#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Metric
    import Testing

    extension Allocations {
        @Test
        func `A count on the sink that discards`() {
            let counter = Metric.Discard().counter("requests")
            Self.record("Metric.Discard.increment(by:)", expected: 0) {
                Benchmark.consume(counter.increment(by: 1))
            }
        }

        @Test
        func `Making a counter of the sink that discards`() {
            let sink = Metric.Discard()
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Discard.counter(_:)", expected: 0) {
                Benchmark.consume(sink.counter(identity))
            }
        }

        @Test
        func `A duration taken by the sink that discards`() {
            let timer = Metric.Discard()
            Self.record("Metric.Discard.take(_: Duration)", expected: 0) {
                Benchmark.consume(timer.take(Duration.seconds(1)))
            }
        }
    }
#endif
