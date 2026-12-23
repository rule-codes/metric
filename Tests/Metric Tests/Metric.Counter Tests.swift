import Metric
import Metric_Test_Support
import Testing

@Suite
struct `Metric.Counter Tests` {

    @Test
    func `counts one when no amount is given`() {
        let memory = Metric.Memory()
        let counter = memory.counter("requests")
        counter.increment()
        counter.increment()
        #expect(memory.count("requests") == 2)
    }
}
