#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    import Domain_Name_System
    import Either
    import IP_Address
    import ISO_9945_Kernel_Socket_Address
    import IETF_RFC_1035
    import Testing
    import Thread

    @testable import Domain_Name_System_ISO_9945

    enum `DNS.Resolver.System Tests` {}

    extension `DNS.Resolver.System Tests` {
        @Suite(.timeLimit(.minutes(1)))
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

    private func query(timeout: Duration? = nil) throws(IETF.RFC.`1035`.Domain.Error) -> DNS.Query {
        DNS.Query(name: try IETF.RFC.`1035`.Domain("example.com"), timeout: timeout)
    }

    private func outcome(
        _ query: DNS.Query,
        on pool: Thread.Pool,
        lookup: sending @escaping () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address]
    ) async -> Result<[IP.Address], DNS.Resolver.System.Failure> {
        do throws(DNS.Resolver.System.Failure) {
            return .success(try await DNS.Resolver.System.resolve(query, on: pool, lookup: lookup))
        } catch {
            return .failure(error)
        }
    }

    private func retried(_ query: DNS.Query, on pool: Thread.Pool) async -> Result<[IP.Address], DNS.Resolver.System.Failure> {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(5))
        var result = await outcome(query, on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in [loopbackV6] }
        while result == .failure(.left(.capacity)), clock.now < deadline {
            do {
                try await clock.sleep(for: .milliseconds(1))
            } catch {
                return result
            }
            result = await outcome(query, on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in [loopbackV6] }
        }
        return result
    }

    private func opened(_ gate: Thread.Gate) async -> Bool {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: .seconds(5))
        while !gate.isOpen {
            guard clock.now < deadline else { return false }
            do {
                try await clock.sleep(for: .milliseconds(1))
            } catch {
                return false
            }
        }
        return true
    }

    extension `DNS.Resolver.System Tests`.`System Resolver Tests`.Unit {
        @Test
        func `numeric IPv4 address comes back as itself`() throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            let answers = try DNS.Resolver.System.addresses(of: "127.0.0.1", family: .any)
            #expect(answers == [loopbackV4])
        }

        @Test
        func `numeric IPv6 address comes back as itself`() throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            let answers = try DNS.Resolver.System.addresses(of: "::1", family: .any)
            #expect(answers == [loopbackV6])
        }

        @Test
        func `public numeric address keeps every octet`() throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            let answers = try DNS.Resolver.System.addresses(of: "192.0.2.10", family: .v4)
            #expect(answers == [.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0xC000_020A))])
            let six = try DNS.Resolver.System.addresses(of: "2001:db8::a:1", family: .v6)
            #expect(six == [.v6(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0x000a, 0x0001))])
        }

        @Test
        func `a query without a timeout gets 10 seconds`() throws(IETF.RFC.`1035`.Domain.Error) {
            #expect(DNS.Resolver.System.timeout(of: try query()) == .seconds(10))
            #expect(DNS.Resolver.System.timeout(of: try query(timeout: .seconds(2))) == .seconds(2))
        }

        @Test
        func `an answer with no address throws no name`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1)))
            let result = await outcome(try query(), on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in [] }
            #expect(result == .failure(.right(.noName)))
            pool.shutdown()
        }
    }

    extension `DNS.Resolver.System Tests`.`System Resolver Tests`.Unit {
        @Test
        func `a lookup keeps the port of each address`() throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            let answers = try DNS.Resolver.System.lookup(
                node: .init("127.0.0.1"),
                service: "8080",
                hints: .init(options: .numericHost, kind: .stream)
            )
            #expect(answers.count == 1)
            #expect(answers.first?.address.ipv4?.port == 8080)
        }

        @Test
        func `a lookup of text that is no address fails when only addresses are allowed`() {
            #expect(throws: ISO.`9945`.Kernel.Socket.Address.Info.Error.noName) {
                try DNS.Resolver.System.lookup(node: .init("not an address"), hints: .init(options: .numericHost))
            }
        }
    }

    extension `DNS.Resolver.System Tests`.`System Resolver Tests`.`Edge Case` {
        @Test
        func `a lookup of a scoped IPv6 address keeps its zone`() throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) {
            let answers = try DNS.Resolver.System.lookup(
                node: .init("fe80::1%1"),
                hints: .init(options: .numericHost, kind: .stream)
            )
            #expect(answers.first?.address.ipv6?.scopeId == 1)
        }

        @Test
        func `a cancelled resolve returns while the lookup still blocks`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1), admitted: .init(UInt(1)), queued: .init(UInt(0))))
            let started = Thread.Gate()
            let release = Thread.Gate()
            let request = Task { [query = try query()] in
                await outcome(query, on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                    started.open()
                    release.wait()
                    return [loopbackV4]
                }
            }
            #expect(await opened(started))
            request.cancel()
            #expect(await request.value == .failure(.left(.cancelled)))
            #expect(!release.isOpen)
            release.open()
            pool.shutdown()
        }

        @Test
        func `a query past its timeout fails with timeout`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1)))
            let release = Thread.Gate()
            let result = await outcome(try query(timeout: .milliseconds(50)), on: pool) {
                () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                release.wait()
                return [loopbackV4]
            }
            #expect(result == .failure(.left(.timeout)))
            release.open()
            pool.shutdown()
        }

        @Test(arguments: [Duration(attoseconds: .max), .seconds(Int64.max)])
        func `a query that may take longer than any clock counts is answered`(_ timeout: Duration) async throws(IETF.RFC.`1035`.Domain.Error) {
            #expect(DNS.Resolver.System.timeout(of: try query(timeout: timeout)) == .seconds(3_155_760_000))
            let pool = Thread.Pool(.init(workers: .init(1)))
            let result = await outcome(try query(timeout: timeout), on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                [loopbackV4]
            }
            #expect(result == .success([loopbackV4]))
            pool.shutdown()
        }

        @Test(arguments: [Duration(attoseconds: .min), .seconds(-1), .zero])
        func `a query whose time is over before it starts fails with timeout`(_ timeout: Duration) async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1)))
            let release = Thread.Gate()
            let result = await outcome(try query(timeout: timeout), on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                release.wait()
                return [loopbackV4]
            }
            #expect(result == .failure(.left(.timeout)))
            release.open()
            pool.shutdown()
        }

        @Test
        func `a call beyond the limit fails at once and a later call succeeds`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1), admitted: .init(UInt(1)), queued: .init(UInt(0))))
            let started = Thread.Gate()
            let release = Thread.Gate()
            let first = Task { [query = try query()] in
                await outcome(query, on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                    started.open()
                    release.wait()
                    return [loopbackV4]
                }
            }
            #expect(await opened(started))
            let beyond = await outcome(try query(), on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in [loopbackV4] }
            #expect(beyond == .failure(.left(.capacity)))
            #expect(!release.isOpen)
            release.open()
            #expect(await first.value == .success([loopbackV4]))

            let again = await retried(try query(), on: pool)
            #expect(again == .success([loopbackV6]))
            pool.shutdown()
        }

        @Test
        func `the lookup's own failure is on the right`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let pool = Thread.Pool(.init(workers: .init(1)))
            let result = await outcome(try query(), on: pool) { () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                throw .fail
            }
            #expect(result == .failure(.right(.fail)))
            pool.shutdown()
        }

        @Test
        func `name under invalid fails with a typed error`() async throws(IETF.RFC.`1035`.Domain.Error) {
            let query = DNS.Query(name: try IETF.RFC.`1035`.Domain("nothing.invalid"))
            do throws(DNS.Resolver.System.Failure) {
                let answers = try await DNS.Resolver.System().resolve(query)
                Issue.record("Expected a failure, got \(answers)")
            } catch {
                #expect(error == .right(.noName) || error == .right(.again) || error == .right(.fail))
            }
        }
    }

    extension `DNS.Resolver.System Tests`.`System Resolver Tests`.Integration {
        @Test
        func `localhost resolves to loopback addresses`() async throws {
            let query = DNS.Query(name: try IETF.RFC.`1035`.Domain("localhost"))
            let answers = try await DNS.Resolver.System().resolve(query)
            #expect(!answers.isEmpty)
            #expect(answers.allSatisfy(isLoopback))
        }

        @Test
        func `localhost restricted to IPv4 gives only IPv4 loopback`() async throws {
            let query = DNS.Query(name: try IETF.RFC.`1035`.Domain("localhost"), family: .v4)
            let answers = try await DNS.Resolver.System().resolve(query)
            #expect(answers.contains(loopbackV4))
            #expect(answers.allSatisfy { if case .v4 = $0 { true } else { false } })
        }
    }

#endif
