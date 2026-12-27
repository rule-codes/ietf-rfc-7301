public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`7301` {
    @frozen public struct Extension: Hashable {
        public let protocols: [ProtocolIdentifier]

        init(__unchecked: Void, protocols: [ProtocolIdentifier]) {
            self.protocols = protocols
        }

        public init(protocols: [ProtocolIdentifier]) throws(Error) {
            guard !protocols.isEmpty else {
                throw Error.noProtocols
            }
            let length = Self.length(of: protocols)
            guard length <= 65535 else {
                throw Error.tooLong(Int(clamping: length))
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

    public static let extensionType: IETF.RFC.`9846`.ExtensionType = .alpn

    public var extensionData: IETF.RFC.`9846`.Extension.Data {
        get throws(IETF.RFC.`9846`.Extension.Data.Error) {
            var data: [Byte] = []
            data.reserveCapacity(Int(truncatingIfNeeded: 2 &+ Self.length(of: protocols)))
            Self.serialize(self, into: &data)
            return try IETF.RFC.`9846`.Extension.Data(type: Self.extensionType, data: data)
        }
    }
}

extension IETF.RFC.`7301`.Extension {
    static func length(of protocols: [IETF.RFC.`7301`.ProtocolIdentifier]) -> Int64 {
        protocols.reduce(0) { $0 &+ $1.encodedLength }
    }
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
        IETF.RFC.`7301`.Wire.appendLength16(length(of: ext.protocols), into: &buffer)
        for proto in ext.protocols {
            IETF.RFC.`7301`.ProtocolIdentifier.serialize(proto, into: &buffer)
        }
    }

    public init<Bytes: Swift::Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var protocols: [IETF.RFC.`7301`.ProtocolIdentifier] = []
        var fault: IETF.RFC.`7301`.ProtocolIdentifier.Error?
        do throws(IETF.RFC.`7301`.Wire.Error) {
            var reader = IETF.RFC.`7301`.Wire.Reader(ArraySlice(bytes))
            var list = IETF.RFC.`7301`.Wire.Reader(try reader.vector16())
            try reader.expectEnd()
            while !list.isAtEnd {
                let name = Array(try list.vector8())
                do throws(IETF.RFC.`7301`.ProtocolIdentifier.Error) {
                    protocols.append(try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: name))
                } catch {
                    fault = error
                }
            }
        } catch {
            switch error {
            case .trailingData(let remaining): throw .trailingData(remaining)
            case .truncated: throw .truncated
            }
        }

        if let fault { throw .name(fault) }
        guard !protocols.isEmpty else { throw .noProtocols }
        self.init(__unchecked: (), protocols: protocols)
    }
}

extension IETF.RFC.`7301`.Extension {
    public static let http2 = Self(__unchecked: (), protocols: [.h2, .http1_1])

    public static let http3 = Self(__unchecked: (), protocols: [.h3])

    public static let http1_1 = Self(__unchecked: (), protocols: [.http1_1])
}
