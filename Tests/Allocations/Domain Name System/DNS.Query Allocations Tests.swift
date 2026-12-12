#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Domain_Name_System
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        static let domain = try! IETF.RFC.`1035`.Domain("example.com")

        @Test
        func `query`() {
            Self.record("DNS.Query.init(name:family:timeout:)", expected: 0) {
                Benchmark.consume(DNS.Query(name: Self.domain, family: .v4, timeout: .seconds(1)))
            }
        }
    }
#endif
