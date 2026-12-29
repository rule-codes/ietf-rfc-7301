# ietf-rfc-7301

An independent implementation of IETF RFC 7301. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you build or read the ALPN extension of a TLS handshake, to offer or pick an application protocol such as HTTP/2.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-7301", branch: "main")`
- `.product(name: "IETF RFC 7301", package: "ietf-rfc-7301")`
- `.product(name: "IETF RFC 7301 Standard Library Integration", package: "ietf-rfc-7301")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 7301` (library)
- `IETF RFC 7301 Standard Library Integration` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_7301

- `IETF.RFC.7301` (enum)
- `IETF.RFC.7301.Extension` (struct)
- `IETF.RFC.7301.Extension.Error` (enum)
- `IETF.RFC.7301.ProtocolIdentifier` (struct)
- `IETF.RFC.7301.ProtocolIdentifier.Error` (enum)
