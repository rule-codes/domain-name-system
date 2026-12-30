#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    public import Domain_Name_System
    public import ISO_9945_Kernel_Socket_Address

    extension DNS.Resolver.System {

        public static func lookup(
            // swift-linter:disable:next raw concept
            // REASON: the node name of getaddrinfo, which takes a scoped IPv6 address such as fe80::1%eth0; a URI's host holds none.
            host: Swift.String,
            service: Swift.String? = nil,
            hints: ISO.`9945`.Kernel.Socket.Address.Info.Hints = .init()
        ) throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [ISO.`9945`.Kernel.Socket.Address.Info] {
            try ISO.`9945`.Kernel.Socket.Address.Info.List.get(host: host, service: service, hints: hints).entries
        }
    }

#endif
