#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Domain_Name_System
    import Domain_Name_System_IETF_RFC_3986
    import IETF_RFC_3986
    import IP_Address
    import Testing

    private struct Fixed: DNS.Resolver.`Protocol` {
        let answer: [IP.Address]

        func resolve(_ query: DNS.Query) async throws(Never) -> [IP.Address] { answer }
    }

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let host = IETF.RFC.`3986`.URI.Host.registeredName("localhost")

        @Test
        func `addresses of a registered name`() {
            let resolver = Fixed(answer: [])
            Self.record("DNS.Resolver.`Protocol`.addresses(of:family:timeout:)", expected: 1) {
                do { Benchmark.consume(try await resolver.addresses(of: Self.host)) } catch {}
            }
        }
    }
#endif
