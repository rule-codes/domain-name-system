#if IETF_RFC_3986

    public import Domain_Name_System
    public import Either
    public import IETF_RFC_1035
    public import IETF_RFC_3986
    public import IP_Address

    #if !hasFeature(Embedded)

        extension DNS.Resolver.`Protocol` {

            public func addresses(
                of host: IETF.RFC.`3986`.URI.Host,
                family: DNS.Query.Family = .any,
                timeout: Swift.Duration? = nil
            ) async throws(Either<DNS.Resolver.Host.Error, Failure>) -> [IP.Address] {
                let name: String
                switch host {
                case .ipv4(let literal):
                    return [.v4(literal)]

                case .ipv6(let literal):
                    return [.v6(literal)]

                case .ipvFuture(let literal):
                    throw .left(.unsupportedAddressMechanism(versionFlag: literal.versionFlag))

                case .registeredName(let registered):
                    name = registered
                }
                let domain: IETF.RFC.`1035`.Domain
                do throws(IETF.RFC.`1035`.Domain.Error) {
                    domain = try IETF.RFC.`1035`.Domain(name)
                } catch {
                    throw .left(.domain(error))
                }
                do throws(Failure) {
                    return try await resolve(DNS.Query(name: domain, family: family, timeout: timeout))
                } catch {
                    throw .right(error)
                }
            }
        }

    #endif

#endif
