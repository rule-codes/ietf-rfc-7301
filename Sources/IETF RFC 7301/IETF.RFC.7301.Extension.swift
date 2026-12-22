public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`7301` {
    @frozen public struct Extension: Sendable, Hashable {
        public let protocols: [ProtocolIdentifier]

        init(__unchecked: Void, protocols: [ProtocolIdentifier]) {
            self.protocols = protocols
        }

        public init(protocols: [ProtocolIdentifier]) throws(Error) {
            guard !protocols.isEmpty else {
                throw Error.noProtocols
            }
            let length = protocols.reduce(0) { $0 + $1.encodedLength }
            guard length <= 65535 else {
                throw Error.tooLong(length)
            }
            self.init(__unchecked: (), protocols: protocols)
        }

        public init(selected: ProtocolIdentifier) {
            self.init(__unchecked: (), protocols: [selected])
        }
    }
}

extension IETF.RFC.`7301`.Extension {
    public var selected: IETF.RFC.`7301`.ProtocolIdentifier? {
        protocols.first
    }

    public static let extensionType: IETF.RFC.`8446`.ExtensionType = .alpn

    public var extensionData: IETF.RFC.`8446`.Extension.Data {
        get throws(IETF.RFC.`8446`.Extension.Data.Error) {
            var data: [Byte] = []
            data.reserveCapacity(2 + protocols.reduce(0) { $0 + $1.encodedLength })
            Self.serialize(self, into: &data)
            return try IETF.RFC.`8446`.Extension.Data(type: Self.extensionType, data: data)
        }
    }
}

extension IETF.RFC.`7301`.Extension {
}

extension IETF.RFC.`7301`.Extension.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .noProtocols:
            return "ALPN extension requires at least one protocol"

        case .tooLong(let length):
            return "ALPN protocol list too long: \(length) bytes (max 65535)"

        case .name(let error):
            return "ALPN protocol name invalid: \(error)"

        case .truncated:
            return "ALPN extension body truncated"

        case .trailingData(let remaining):
            return "ALPN extension body has \(remaining) trailing byte(s)"
        }
    }
}

extension IETF.RFC.`7301`.Extension: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ ext: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        let length = ext.protocols.reduce(0) { $0 + $1.encodedLength }
        IETF.RFC.`7301`.Wire.appendLength16(length, into: &buffer)
        for proto in ext.protocols {
            IETF.RFC.`7301`.ProtocolIdentifier.serialize(proto, into: &buffer)
        }
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let entries: [[Byte]]
        do throws(IETF.RFC.`7301`.Wire.Error) {
            var reader = IETF.RFC.`7301`.Wire.Reader(Array(bytes))
            var list = IETF.RFC.`7301`.Wire.Reader(try reader.vector16())
            try reader.expectEnd()
            var collected: [[Byte]] = []
            while !list.isAtEnd {
                collected.append(try list.vector8())
            }
            entries = collected
        } catch {
            switch error {
            case .trailingData(let remaining): throw .trailingData(remaining)
            case .truncated, .lengthOverflow: throw .truncated
            }
        }

        guard !entries.isEmpty else { throw .noProtocols }

        var protocols: [IETF.RFC.`7301`.ProtocolIdentifier] = []
        protocols.reserveCapacity(entries.count)
        for entry in entries {
            do throws(IETF.RFC.`7301`.ProtocolIdentifier.Error) {
                protocols.append(try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: entry))
            } catch {
                throw .name(error)
            }
        }
        self.init(__unchecked: (), protocols: protocols)
    }
}

extension IETF.RFC.`7301`.Extension {
    public static let http2 = Self(__unchecked: (), protocols: [.h2, .http1_1])

    public static let http3 = Self(__unchecked: (), protocols: [.h3])

    public static let http1_1 = Self(__unchecked: (), protocols: [.http1_1])
}
