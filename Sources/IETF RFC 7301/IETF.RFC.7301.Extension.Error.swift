import Binary
import IETF_RFC_8446

extension IETF.RFC.`7301`.Extension {
    /// Errors that can occur when creating or parsing ALPN extensions
    public enum Error: Swift.Error, Sendable, Equatable {
        /// Protocol list cannot be empty
        case noProtocols

        /// The serialized `protocol_name_list` exceeds 65535 bytes
        case tooLong(_ length: Int)

        /// A `ProtocolName` entry in the list failed validation
        case name(IETF.RFC.`7301`.ProtocolIdentifier.Error)

        /// The input ended before a field was complete
        case truncated

        /// Bytes remained after the `ProtocolNameList` structure
        case trailingData(_ remaining: Int)
    }
}
