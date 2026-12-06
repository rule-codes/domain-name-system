#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    import Domain_Name_System
    import IP_Address
    import ISO_9945_Kernel_Socket_Address
    import IETF_RFC_1035
    import Testing

    @testable import Domain_Name_System_ISO_9945

    enum `DomainNameSystem.Resolver.System Tests` {}

    extension `DomainNameSystem.Resolver.System Tests` {
        @Suite
        struct `System Resolver Tests` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
        }
    }

    private let loopbackV4 = IP.Address.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0x7F00_0001))
    private let loopbackV6 = IP.Address.v6(IETF.RFC.`4291`.IPv6.Address(0, 0, 0, 0, 0, 0, 0, 1))

    private func isLoopback(_ address: IP.Address) -> Bool {
        switch address {
        case .v4(let v4): v4.rawValue >> 24 == 127
        case .v6(let v6): IP.Address.v6(v6) == loopbackV6
        }
    }

    extension `DomainNameSystem.Resolver.System Tests`.`System Resolver Tests`.Unit {
        @Test
        func `numeric IPv4 address comes back as itself`() throws(DomainNameSystem.Resolver.System.Failure) {
            let answers = try DomainNameSystem.Resolver.System.addresses(of: "127.0.0.1", family: .any)
            #expect(answers == [loopbackV4])
        }

        @Test
        func `numeric IPv6 address comes back as itself`() throws(DomainNameSystem.Resolver.System.Failure) {
            let answers = try DomainNameSystem.Resolver.System.addresses(of: "::1", family: .any)
            #expect(answers == [loopbackV6])
        }

        @Test
        func `public numeric address keeps every octet`() throws(DomainNameSystem.Resolver.System.Failure) {
            let answers = try DomainNameSystem.Resolver.System.addresses(of: "192.0.2.10", family: .v4)
            #expect(answers == [.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0xC000_020A))])
            let six = try DomainNameSystem.Resolver.System.addresses(of: "2001:db8::a:1", family: .v6)
            #expect(six == [.v6(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0x000a, 0x0001))])
        }
    }

    extension `DomainNameSystem.Resolver.System Tests`.`System Resolver Tests`.Integration {
        @Test
        func `localhost resolves to loopback addresses`() async throws {
            let query = DomainNameSystem.Query(name: try IETF.RFC.`1035`.Domain("localhost"))
            let answers = try await DomainNameSystem.Resolver.System().resolve(query)
            #expect(!answers.isEmpty)
            #expect(answers.allSatisfy(isLoopback))
        }

        @Test
        func `localhost restricted to IPv4 gives only IPv4 loopback`() async throws {
            let query = DomainNameSystem.Query(name: try IETF.RFC.`1035`.Domain("localhost"), family: .v4)
            let answers = try await DomainNameSystem.Resolver.System().resolve(query)
            #expect(answers.contains(loopbackV4))
            #expect(answers.allSatisfy { if case .v4 = $0 { true } else { false } })
        }
    }

    extension `DomainNameSystem.Resolver.System Tests`.`System Resolver Tests`.`Edge Case` {
        @Test
        func `name under invalid fails with a typed error`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let query = DomainNameSystem.Query(name: try IETF.RFC.`1035`.Domain("nothing.invalid"))
            do throws(DomainNameSystem.Resolver.System.Failure) {
                let answers = try await DomainNameSystem.Resolver.System().resolve(query)
                Issue.record("Expected a failure, got \(answers)")
            } catch {
                #expect(error == .noName || error == .again || error == .fail)
            }
        }
    }

#endif
