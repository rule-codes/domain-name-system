#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Domain_Name_System
    import Domain_Name_System_ISO_9945
    import IETF_RFC_1035
    import Testing

    extension Allocations {
        @Test
        func `system resolver`() throws {
            let localhost = DNS.Query(name: try IETF.RFC.`1035`.Domain("localhost"), family: .v4)
            Self.record("DNS.Resolver.System.init()", expected: 0) {
                Benchmark.consume(DNS.Resolver.System())
            }
            Self.record("DNS.Resolver.System.resolve(_:)", expected: 9) {
                do { Benchmark.consume(try await DNS.Resolver.System().resolve(localhost)) } catch {}
            }
        }
    }
#endif
