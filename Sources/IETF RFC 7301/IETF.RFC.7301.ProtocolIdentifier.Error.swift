extension IETF.RFC.`7301`.ProtocolIdentifier {
    @frozen public enum Error: Swift.Error, Equatable {
        case empty

        case tooLong(_ length: Int)
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Protocol identifier cannot be empty"

        case .tooLong(let length):
            return "Protocol identifier too long: \(length) bytes (max 255)"
        }
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier.Error: Swift.Hashable {}
