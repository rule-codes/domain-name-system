import Domain_Name_System
import Domain_Name_System_Test_Support
import IETF_RFC_1035
import IP_Address
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang)
struct `DNS.Resolver.Laws Tests` {}

private let four = IP.Address.v4(IETF.RFC.`791`.IPv4.Address(rawValue: 0xC000_020A))
private let six = IP.Address.v6(IETF.RFC.`4291`.IPv6.Address(0x2001, 0x0db8, 0, 0, 0, 0, 0, 1))

private struct Zone: DNS.Resolver.`Protocol` {
    func resolve(_ query: DNS.Query) async throws(Never) -> [IP.Address] {
        switch query.family {
        case .any: [six, four]
        case .v4: [four]
        case .v6: [six]
        }
    }
}

private struct Deaf: DNS.Resolver.`Protocol` {
    func resolve(_ query: DNS.Query) async throws(Never) -> [IP.Address] { [six, four] }
}

private func query(_ family: DNS.Query.Family) throws(IETF.RFC.`1035`.Domain.Error) -> DNS.Query {
    DNS.Query(name: try IETF.RFC.`1035`.Domain("example.com"), family: family)
}

extension `DNS.Resolver.Laws Tests` {
    @Test(arguments: [DNS.Query.Family.any, .v4, .v6])
    func `a resolver that answers with the family asked for keeps family`(_ family: DNS.Query.Family) async throws {
        #expect(await DNS.Resolver.Laws.family(Zone(), answering: try query(family)))
    }

    @Test(arguments: [DNS.Query.Family.v4, .v6])
    func `a resolver that does not read the family asked for breaks family`(_ family: DNS.Query.Family) async throws {
        #expect(await !DNS.Resolver.Laws.family(Deaf(), answering: try query(family)))
    }
}
