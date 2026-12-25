import Binary
import IETF_RFC_9846

extension IETF.RFC.`7301`.Extension {
    @frozen public enum Error: Swift.Error, Equatable {
        case noProtocols

        case tooLong(_ length: Int)

        case name(IETF.RFC.`7301`.ProtocolIdentifier.Error)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`7301`.Extension.Error: Swift.Hashable {}
