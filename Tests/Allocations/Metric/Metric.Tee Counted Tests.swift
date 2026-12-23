#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Metric
    import Testing

    extension Allocations {
        static let tee = Metric.Tee(Metric.Discard(), Metric.Discard())

        @Test
        func `Making a tee`() {
            Self.record("Metric.Tee.init(_:)", expected: 0) {
                Benchmark.consume(Metric.Tee(Metric.Discard(), Metric.Discard()))
            }
        }

        @Test
        func `A count on a tee`() {
            Self.record("Metric.Tee.increment(by:)", expected: 0) {
                Benchmark.consume(Self.tee.increment(by: 1))
            }
        }

        @Test
        func `Setting a counter of a tee to zero`() {
            Self.record("Metric.Tee.reset()", expected: 0) {
                Benchmark.consume(Self.tee.reset())
            }
        }

        @Test
        func `Setting a gauge of a tee`() {
            Self.record("Metric.Tee.set(to:)", expected: 0) {
                Benchmark.consume(Self.tee.set(to: 1))
            }
        }

        @Test
        func `Moving a gauge of a tee`() {
            Self.record("Metric.Tee.move(by:)", expected: 0) {
                Benchmark.consume(Self.tee.move(by: 1))
            }
        }

        @Test
        func `A value taken by a tee`() {
            Self.record("Metric.Tee.take(_: Double)", expected: 0) {
                Benchmark.consume(Self.tee.take(1.5 as Double))
            }
        }

        @Test
        func `A duration taken by a tee`() {
            Self.record("Metric.Tee.take(_: Duration)", expected: 0) {
                Benchmark.consume(Self.tee.take(Duration.seconds(1)))
            }
        }

        @Test
        func `Making a counter of a tee`() {
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Tee.counter(_:)", expected: 0) {
                Benchmark.consume(Self.tee.counter(identity))
            }
        }

        @Test
        func `Making a gauge of a tee`() {
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Tee.gauge(_:)", expected: 0) {
                Benchmark.consume(Self.tee.gauge(identity))
            }
        }

        @Test
        func `Making a distribution of a tee`() {
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Tee.distribution(_:)", expected: 0) {
                Benchmark.consume(Self.tee.distribution(identity))
            }
        }

        @Test
        func `Making a timer of a tee`() {
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Tee.timer(_:)", expected: 0) {
                Benchmark.consume(Self.tee.timer(identity))
            }
        }

        @Test
        func `Releasing a metric of a tee`() {
            let identity: Metric.Identity = "requests"
            Self.record("Metric.Tee.release(_:_:)", expected: 0) {
                Benchmark.consume(Self.tee.release(.counter, identity))
            }
        }
    }
#endif
