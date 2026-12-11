import ASCII
public import Binary
public import Byte

extension IETF.RFC.`7301` {
    @frozen public struct ProtocolIdentifier: Sendable, Hashable {
        public let rawValue: [Byte]

        init(__unchecked: Void, rawValue: [Byte]) {
            self.rawValue = rawValue
        }

        public init(rawValue: [Byte]) throws(Error) {
            guard !rawValue.isEmpty else {
                throw Error.empty
            }
            guard rawValue.count <= 255 else {
                throw Error.tooLong(rawValue.count)
            }
            self.init(__unchecked: (), rawValue: rawValue)
        }

        public init(_ string: some StringProtocol) throws(Error) {
            try self.init(rawValue: string.utf8.map(Byte.init(bitPattern:)))
        }
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier {
    var encodedLength: Int {
        1 + rawValue.count
    }

    var length: UInt8 {
        UInt8(rawValue.count)
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ proto: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(proto.length))
        buffer.append(contentsOf: proto.rawValue)
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier: CustomStringConvertible {
    public var description: String {
        String(decoding: rawValue, as: UTF8.self)
    }
}

extension IETF.RFC.`7301`.ProtocolIdentifier: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let string = try container.decode(String.self)
        do throws(Error) {
            try self.init(string as String)
        } catch {
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Invalid protocol identifier: \(error)"
                )
            )
        }
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}
