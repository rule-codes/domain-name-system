#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    public import Domain_Name_System
    public import Either
    public import IP_Address
    internal import IP_Address_ISO_9945
    public import ISO_9945_Kernel_Socket_Address
    internal import IETF_RFC_1035
    public import Thread

    extension DNS.Resolver {

        @frozen public struct System {

            public init() {}
        }
    }

    extension DNS.Resolver.System: DNS.Resolver.`Protocol` {

        public typealias Failure = Either<Thread.Pool.Error, ISO.`9945`.Kernel.Socket.Address.Info.Error>

        public func resolve(_ query: DNS.Query) async throws(Failure) -> [IP.Address] {
            let name = query.name.name
            let family = query.family
            return try await Self.resolve(query, on: Self.pool) {
                () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] in
                try Self.addresses(of: name, family: family)
            }
        }
    }

    extension DNS.Resolver.System {

        static let pool = Thread.Pool(.init(workers: .init(8), admitted: .init(UInt(8)), queued: .init(UInt(56))))

        static let timeout: Swift.Duration = .seconds(10)

        static let century: Swift.Duration = .seconds(3_155_760_000)

        static func timeout(of query: DNS.Query) -> Swift.Duration {
            guard let asked = query.timeout else { return timeout }
            return min(max(asked, .zero), century)
        }

        static func resolve(
            _ query: DNS.Query,
            on pool: Thread.Pool,
            lookup: sending @escaping () throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address]
        ) async throws(Failure) -> [IP.Address] {
            let answers = try await pool.run(timeout: timeout(of: query), lookup)
            guard !answers.isEmpty else { throw .right(.noName) }
            return answers
        }

        static func addresses(
            of node: Swift.String,
            family: DNS.Query.Family
        ) throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [IP.Address] {
            let hints = ISO.`9945`.Kernel.Socket.Address.Info.Hints(
                family: family.socket,
                kind: .stream
            )
            let list = try ISO.`9945`.Kernel.Socket.Address.Info.List.get(host: node, hints: hints)
            return list.entries.compactMap { entry in IP.Address(entry.address) }
        }
    }

    extension DNS.Query.Family {

        fileprivate var socket: ISO.`9945`.Kernel.Socket.Address.Family {
            switch self {
            case .any: .unspecified
            case .v4: .inet
            case .v6: .inet6
            }
        }
    }

    extension DNS.Resolver.System: Swift.Equatable {}
    extension DNS.Resolver.System: Swift.Hashable {}

#endif
