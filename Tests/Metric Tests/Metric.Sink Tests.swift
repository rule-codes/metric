import Metric
import Metric_Test_Support
import Testing

@Suite
struct `Metric.Sink Tests` {

    let memory = Metric.Memory()

    @Test
    func `keeps the laws of a counter`() {
        #expect(Metric.Laws.growth(memory, count: memory.count))
        #expect(Metric.Laws.greatest(memory, count: memory.count))
        #expect(Metric.Laws.identity(memory, count: memory.count))
        #expect(Metric.Laws.release(memory, count: memory.count))
    }

    @Test
    func `loses no count of many tasks`() async {
        #expect(await Metric.Laws.contention(memory, count: memory.count))
    }

    @Test
    func `keeps the laws of a gauge, a distribution and a timer`() {
        #expect(Metric.Laws.level(memory, level: memory.level))
        #expect(Metric.Laws.distribution(memory, taken: { memory.values($0)?.count }))
        #expect(Metric.Laws.timer(memory, taken: { memory.durations($0)?.count }))
    }

    @Test
    func `gives back what each kind got, in order`() {
        memory.counter("requests").increment(by: 3)
        memory.gauge("connections").set(to: 4)
        memory.distribution("bytes").take(512)
        memory.distribution("bytes").take(128)
        memory.timer("latency").take(.milliseconds(20))
        memory.timer("latency").take(.milliseconds(5))

        #expect(memory.count("requests") == 3)
        #expect(memory.level("connections") == 4)
        #expect(memory.values("bytes") == [512, 128])
        #expect(memory.durations("latency") == [.milliseconds(20), .milliseconds(5)])
    }

    @Test
    func `has nothing for a metric that was never made`() {
        #expect(memory.count("requests") == nil)
        #expect(memory.level("requests") == nil)
        #expect(memory.values("requests") == nil)
        #expect(memory.durations("requests") == nil)
    }

    @Test(arguments: Metric.Kind.allCases)
    func `releases one kind and keeps the others of the same identity`(kind: Metric.Kind) {
        memory.counter("shared").increment()
        memory.gauge("shared").set(to: 1)
        memory.distribution("shared").take(1)
        memory.timer("shared").take(.seconds(1))
        memory.release(kind, "shared")

        #expect(memory.count("shared") == (kind == .counter ? nil : 1))
        #expect(memory.level("shared") == (kind == .gauge ? nil : 1))
        #expect(memory.values("shared") == (kind == .distribution ? nil : [1]))
        #expect(memory.durations("shared") == (kind == .timer ? nil : [.seconds(1)]))
    }
}
