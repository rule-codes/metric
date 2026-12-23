import Metric
import Metric_Test_Support
import Testing

@Suite
struct `Metric.Discard Tests` {

    struct Library {
        let sink: any Metric.Sink

        func run() {
            let requests = sink.counter("requests")
            requests.increment(by: .max)
            requests.increment()
            requests.reset()
            requests.increment(by: 2)
            sink.gauge("connections").set(to: 1)
            sink.gauge("connections").move(by: 2)
            sink.distribution("bytes").take(512)
            sink.timer("latency").take(.seconds(1))
            sink.release(.timer, "latency")
        }
    }

    @Test
    func `takes every call and holds nothing`() {
        Library(sink: Metric.Discard()).run()
        #expect(MemoryLayout<Metric.Discard>.size == 0)
        #expect(MemoryLayout<Metric.Discard.Counter>.size == 0)
    }

    @Test
    func `leaves the laws of the sink beside it whole`() {
        let memory = Metric.Memory()
        let tee = Metric.Tee(Metric.Discard(), memory)
        #expect(Metric.Laws.growth(tee, count: memory.count))
        #expect(Metric.Laws.release(tee, count: memory.count))
    }

    @Test
    func `stands in for a memory without a change in the library`() {
        let memory = Metric.Memory()
        Library(sink: memory).run()
        #expect(memory.count("requests") == 2)
        #expect(memory.level("connections") == 3)
        #expect(memory.values("bytes") == [512])
        #expect(memory.durations("latency") == nil)
    }
}
