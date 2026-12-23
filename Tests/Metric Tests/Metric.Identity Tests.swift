import Metric
import Testing

@Suite
struct `Metric.Identity Tests` {

    let method = Metric.Label(name: "method", value: "GET")
    let status = Metric.Label(name: "status", value: "200")

    @Test
    func `keeps its name and its labels in the order given`() {
        let identity = Metric.Identity(name: "requests", labels: [status, method])
        #expect(identity.name == "requests")
        #expect(identity.labels.map(\.name) == ["status", "method"])
        #expect(identity.labels.map(\.value) == ["200", "GET"])
    }

    @Test
    func `labels in another order make another identity`() {
        let one = Metric.Identity(name: "requests", labels: [method, status])
        let other = Metric.Identity(name: "requests", labels: [status, method])
        #expect(one != other)
        #expect(Set([one, other, one]).count == 2)
    }

    @Test
    func `the same name with other labels is another identity`() {
        #expect(Metric.Identity(name: "requests", labels: [method]) != "requests")
        #expect(Metric.Identity(name: "requests", labels: [method]) != Metric.Identity(name: "requests", labels: [status]))
    }

    @Test
    func `a string literal is a name without labels`() {
        let identity: Metric.Identity = "requests"
        #expect(identity == Metric.Identity(name: "requests"))
    }
}
