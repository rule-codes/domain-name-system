#if IETF_RFC_3986

    import Domain_Name_System
    import Either
    import IETF_RFC_1035
    import IETF_RFC_3986
    import IP_Address
    import Standard_Library_Extensions_Test_Support
    import Testing

    @testable import Domain_Name_System_IETF_RFC_3986

    enum `DNS.Resolver.Protocol Host Tests` {}

    extension `DNS.Resolver.Protocol Host Tests` {
        @Suite(.hang)
        struct `Host Addresses Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    private enum Refusal: Swift.Error, Equatable {
        case asked
        case unreachable
    }

    private struct Refusing: DNS.Resolver.`Protocol` {
        func resolve(_ query: DNS.Query) async throws(Refusal) -> [IP.Address] {
            throw .asked
        }
    }

    private struct Unreachable: DNS.Resolver.`Protocol` {
        func resolve(_ query: DNS.Query) async throws(Refusal) -> [IP.Address] {
            throw .unreachable
        }
    }

    private struct Fixed: DNS.Resolver.`Protocol` {
        let answer: IP.Address

        func resolve(_ query: DNS.Query) async throws(Refusal) -> [IP.Address] {
            [answer]
        }
    }

    private typealias Failure = Either<DNS.Resolver.Host.Error, Refusal>

    private func outcome<Resolver: DNS.Resolver.`Protocol`>(
        _ resolver: Resolver,
        _ host: IETF.RFC.`3986`.URI.Host
    ) async -> Result<[IP.Address], Failure> where Resolver.Failure == Refusal {
        do throws(Failure) {
            return .success(try await resolver.addresses(of: host))
        } catch {
            return .failure(error)
        }
    }

    private func host(of text: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI.Host {
        guard let host = try IETF.RFC.`3986`.URI(text).host else { throw .invalidURI(text) }
        return host
    }

    extension `DNS.Resolver.Protocol Host Tests`.`Host Addresses Tests`.Unit {
        @Test
        func `an IPv4 literal is its own address and asks no resolver`() async throws {
            let result = await outcome(Refusing(), try host(of: "http://192.0.2.10/"))
            #expect(result == .success([.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0xC000_020A))]))
        }

        @Test
        func `an IPv6 literal is its own address and asks no resolver`() async throws {
            let result = await outcome(Refusing(), try host(of: "http://[fe80::1]/"))
            #expect(result == .success([.v6(IETF.RFC.`4291`.IPv6.Address(0xfe80, 0, 0, 0, 0, 0, 0, 1))]))
        }

        @Test
        func `a registered name is resolved`() async throws {
            let answer = IP.Address.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0x5DB8_D70E))
            let result = await outcome(Fixed(answer: answer), try host(of: "https://example.com/"))
            #expect(result == .success([answer]))
        }
    }

    extension `DNS.Resolver.Protocol Host Tests`.`Host Addresses Tests`.`Edge Case` {
        @Test
        func `a wrong name gives the left side`() async {
            let name = String(repeating: "a", count: 64) + ".example"
            let result = await outcome(Refusing(), .registeredName(name))
            guard case .failure(.left) = result else {
                Issue.record("Expected the name's error, got \(result)")
                return
            }
        }

        @Test
        func `an address of an unknown version is an unsupported mechanism`() async throws {
            let result = await outcome(Refusing(), try host(of: "http://[v1.fe80::a+en1]/"))
            #expect(result == .failure(.left(.unsupportedAddressMechanism(versionFlag: "1"))))
        }

        @Test
        func `a failure of the resolver gives the right side`() async throws {
            let result = await outcome(Unreachable(), try host(of: "https://example.com/"))
            #expect(result == .failure(.right(.unreachable)))
        }
    }

#endif
