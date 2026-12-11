internal import Byte
public import IETF_RFC_7301

extension IETF.RFC.`7301`.ProtocolIdentifier {
    @_disfavoredOverload
    public init(rawValue: [UInt8]) throws(Error) {
        try self.init(rawValue: rawValue.map(Byte.init(bitPattern:)))
    }
}
