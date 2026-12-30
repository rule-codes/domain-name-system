# domain-name-system

Use this package when your code needs to turn a host name into IP addresses but shouldn't depend on how that happens, so the system resolver, a network client or a test stub can be swapped in.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/domain-name-system", branch: "main")`
- `.product(name: "Domain Name System", package: "domain-name-system")`
- `.product(name: "Domain Name System ISO 9945", package: "domain-name-system")`, which needs `traits: ["ISO_9945"]` on the `.package` line
- `.product(name: "Domain Name System IETF RFC 3986", package: "domain-name-system")`, which needs `traits: ["IETF_RFC_3986"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Domain Name System` (library)
- `Domain Name System ISO 9945` (library)
- `Domain Name System IETF RFC 3986` (library)

## Traits

- `ISO_9945`
- `IETF_RFC_3986`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Domain_Name_System

- `DNS` (typealias)
- `Domain Name System` (enum)
- `Domain Name System.Query` (struct)
- `Domain Name System.Query.Family` (enum)
- `Domain Name System.Resolver` (enum)
- `Domain Name System.Resolver.Protocol` (protocol)

### Domain_Name_System_IETF_RFC_3986

- `Domain Name System.Resolver.Host` (enum)
- `Domain Name System.Resolver.Host.Error` (enum)

### Domain_Name_System_ISO_9945

- `Domain Name System.Resolver.System` (struct)
- `Domain Name System.Resolver.System.Failure` (typealias)
