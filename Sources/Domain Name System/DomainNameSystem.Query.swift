public import IETF_RFC_1035

extension DomainNameSystem {

    public struct Query: Sendable, Equatable, Hashable {

        public let name: IETF.RFC.`1035`.Domain

        public let family: Family

        public let timeout: Duration?

        public init(
            name: IETF.RFC.`1035`.Domain,
            family: Family = .any,
            timeout: Duration? = nil
        ) {
            self.name = name
            self.family = family
            self.timeout = timeout
        }
    }
}
