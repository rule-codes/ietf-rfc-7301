import IETF_RFC_7301
import IETF_RFC_7301_Standard_Library_Integration
import Testing

enum `IETF_RFC_7301_ProtocolIdentifier_UInt8 Tests` {}

extension `IETF_RFC_7301_ProtocolIdentifier_UInt8 Tests` {
    @Suite
    struct `RFC 7301 ProtocolIdentifier UInt8 forwarder` {
        @Test
        func `forwarder constructs identifier from [UInt8]`() throws {
            let uint8Bytes: [UInt8] = Array("h2".utf8)
            let proto = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: uint8Bytes)
            #expect(proto.description == "h2")
        }

        @Test
        func `forwarder rejects empty [UInt8]`() {
            let uint8Bytes: [UInt8] = []
            #expect(throws: IETF.RFC.`7301`.ProtocolIdentifier.Error.self) {
                try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: uint8Bytes)
            }
        }

        @Test
        func `forwarder rejects too-long [UInt8]`() {
            let uint8Bytes: [UInt8] = Array(repeating: 0x61, count: 256)
            #expect(throws: IETF.RFC.`7301`.ProtocolIdentifier.Error.self) {
                try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: uint8Bytes)
            }
        }
    }
}
