import ASCII
public import Binary
public import Byte

extension IETF.RFC.`7301` {
    @frozen public struct ProtocolIdentifier: Hashable {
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
    var encodedLength: Int64 {
        1 + Int64(length)
    }

    var length: UInt8 {
        UInt8(truncatingIfNeeded: rawValue.count)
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
