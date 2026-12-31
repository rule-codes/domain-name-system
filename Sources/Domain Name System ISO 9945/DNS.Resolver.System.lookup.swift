#if ISO_9945 && canImport(ISO_9945_Kernel_Socket_Address)

    public import Domain_Name_System
    public import ISO_9945_Kernel_Socket_Address

    extension DNS.Resolver.System {

        public static func lookup(
            node: ISO.`9945`.Kernel.Socket.Address.Info.Node,
            service: Swift.String? = nil,
            hints: ISO.`9945`.Kernel.Socket.Address.Info.Hints = .init()
        ) throws(ISO.`9945`.Kernel.Socket.Address.Info.Error) -> [ISO.`9945`.Kernel.Socket.Address.Info] {
            try ISO.`9945`.Kernel.Socket.Address.Info.List.get(node: node, service: service, hints: hints).entries
        }
    }

#endif
