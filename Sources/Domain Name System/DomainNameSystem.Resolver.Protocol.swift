public import IP_Address

extension DomainNameSystem.Resolver {

    public protocol `Protocol`: Sendable {

        associatedtype Failure: Swift.Error

        func resolve(_ query: DomainNameSystem.Query) async throws(Failure) -> [IP.Address]
    }
}
