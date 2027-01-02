#if !hasFeature(Embedded)

    public import Domain_Name_System
    internal import IP_Address

    extension DNS.Resolver {

        public enum Laws {}
    }

    extension DNS.Resolver.Laws {

        public static func family<Resolver: DNS.Resolver.`Protocol`>(
            _ resolver: Resolver,
            answering query: DNS.Query
        ) async throws(Resolver.Failure) -> Bool {
            try await resolver.resolve(query).allSatisfy { address in
                switch (query.family, address) {
                case (.any, _), (.v4, .v4), (.v6, .v6): true
                case (.v4, .v6), (.v6, .v4): false
                }
            }
        }
    }

#endif
