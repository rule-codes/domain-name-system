#if IETF_RFC_3986

    public import Domain_Name_System
    public import IETF_RFC_1035

    extension DNS.Resolver.Host {

        public enum Error: Swift.Error, Swift.Hashable, Sendable {

            case domain(IETF.RFC.`1035`.Domain.Error)

            case unsupportedAddressMechanism(versionFlag: String)
        }
    }

#endif
