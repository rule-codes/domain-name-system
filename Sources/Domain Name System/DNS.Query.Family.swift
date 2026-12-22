extension DNS.Query {

    @frozen public enum Family: Equatable, Hashable {

        case any

        case v4

        case v6
    }
}
