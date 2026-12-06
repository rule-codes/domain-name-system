#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    public import Domain_Name_System
    public import IP_Address
    public import ISO_9945_Kernel_Socket_Address
    internal import IETF_RFC_1035

    extension DomainNameSystem.Resolver {

        public struct System: Sendable {

            public init() {}
        }
    }

    extension DomainNameSystem.Resolver.System: DomainNameSystem.Resolver.`Protocol` {

        public typealias Failure = ISO.`9945`.Kernel.Socket.Address.Info.Error

        public func resolve(_ query: DomainNameSystem.Query) async throws(Failure) -> [IP.Address] {
            try Self.addresses(of: query.name.name, family: query.family)
        }
    }

    extension DomainNameSystem.Resolver.System {

        static func addresses(
            // swift-linter:disable:next raw concept
            // REASON: getaddrinfo's node text, handed to the C call as it is; resolve(_:) passes a validated RFC 1035 domain, and the tests pass numeric text that a domain cannot hold.
            of node: String,
            family: DomainNameSystem.Query.Family
        ) throws(Failure) -> [IP.Address] {
            let hints = ISO.`9945`.Kernel.Socket.Address.Info.Hints(
                family: family.socket,
                kind: .stream
            )
            let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(host: node, hints: hints)
            return list.entries.compactMap { entry in
                if let v4 = entry.address.ipv4 {
                    return .v4(IETF.RFC.`791`.IPv4.Address(rawValue: UInt32(bigEndian: v4.address)))
                }
                if let v6 = entry.address.ipv6 {
                    let s = v6.segments
                    return .v6(IETF.RFC.`4291`.IPv6.Address(s.0, s.1, s.2, s.3, s.4, s.5, s.6, s.7))
                }
                return nil
            }
        }
    }

    extension DomainNameSystem.Query.Family {

        fileprivate var socket: ISO.`9945`.Kernel.Socket.Address.Family {
            switch self {
            case .any: .unspecified
            case .v4: .inet
            case .v6: .inet6
            }
        }
    }

#endif
