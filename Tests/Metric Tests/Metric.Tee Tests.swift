import Metric
import Metric_Test_Support
import Testing

@Suite
struct `Metric.Tee Tests` {

    let first = Metric.Memory()
    let second = Metric.Memory()

    func both<Reading: Equatable>(_ one: Reading?, _ other: Reading?) -> Reading? {
        one == other ? one : nil
    }

    @Test
    func `keeps the laws of a counter in every part`() {
        let tee = Metric.Tee(first, Metric.Discard(), second)
        #expect(Metric.Laws.growth(tee, count: { both(first.count($0), second.count($0)) }))
        #expect(Metric.Laws.greatest(tee, count: { both(first.count($0), second.count($0)) }))
        #expect(Metric.Laws.identity(tee, count: { both(first.count($0), second.count($0)) }))
        #expect(Metric.Laws.release(tee, count: first.count))
    }

    @Test
    func `releases a counter in its last part as in its first`() {
        #expect(Metric.Laws.release(Metric.Tee(first, second), count: second.count))
    }

    @Test
    func `loses no count of many tasks`() async {
        let tee = Metric.Tee(first, second)
        #expect(await Metric.Laws.contention(tee, count: { both(first.count($0), second.count($0)) }))
    }

    @Test
    func `keeps the laws of a gauge, a distribution and a timer in every part`() {
        let tee = Metric.Tee(first, second)
        #expect(Metric.Laws.level(tee, level: { both(first.level($0), second.level($0)) }))
        #expect(Metric.Laws.distribution(tee, taken: { both(first.values($0), second.values($0))?.count }))
        #expect(Metric.Laws.timer(tee, taken: { both(first.durations($0), second.durations($0))?.count }))
    }

    @Test(arguments: Metric.Kind.allCases)
    func `releases a metric of each kind in every part`(kind: Metric.Kind) {
        let tee = Metric.Tee(first, second)
        tee.counter("shared").increment()
        tee.gauge("shared").set(to: 1)
        tee.distribution("shared").take(1)
        tee.timer("shared").take(.seconds(1))
        tee.release(kind, "shared")

        for memory in [first, second] {
            #expect(memory.count("shared") == (kind == .counter ? nil : 1))
            #expect(memory.level("shared") == (kind == .gauge ? nil : 1))
            #expect(memory.values("shared") == (kind == .distribution ? nil : [1]))
            #expect(memory.durations("shared") == (kind == .timer ? nil : [.seconds(1)]))
        }
    }

    @Test
    func `passes on through a tee inside a tee`() {
        let tee = Metric.Tee(first, Metric.Tee(second))
        tee.counter("requests").increment(by: 2)
        #expect(first.count("requests") == 2)
        #expect(second.count("requests") == 2)
    }
}
