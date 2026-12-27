import Binary
import IETF_RFC_9846
import Testing

@testable import IETF_RFC_7301

enum `IETF.RFC.7301 Tests` {}

extension `IETF.RFC.7301 Tests` {
    @Suite
    struct `RFC 7301 ALPN Tests` {
    }
}

extension `IETF.RFC.7301 Tests`.`RFC 7301 ALPN Tests` {
    @Suite
    struct `Constants Tests` {
        @Test
        func `Extension type is 16`() {
            #expect(IETF.RFC.`7301`.extensionType == 16)
        }
    }

    @Suite
    struct `Protocol Identifier Tests` {
        @Test
        func `Well-known protocols`() {
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.http1_1.description == "http/1.1")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.h2.description == "h2")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.h3.description == "h3")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.h2c.description == "h2c")
        }

        @Test
        func `Create custom protocol`() throws {
            let proto = try IETF.RFC.`7301`.ProtocolIdentifier("my-protocol")
            #expect(proto.description == "my-protocol")
        }

        @Test
        func `Reject empty protocol`() {
            #expect(throws: IETF.RFC.`7301`.ProtocolIdentifier.Error.self) {
                try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: [])
            }
        }

        @Test
        func `Reject too long protocol`() {
            let longBytes: [Byte] = Array(repeating: Byte(0x61), count: 256)

            #expect(throws: IETF.RFC.`7301`.ProtocolIdentifier.Error.self) {
                try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: longBytes)
            }
        }

        @Test
        func `The longest protocol name is written with its length in full`() throws {
            let proto = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x61), count: 255))

            var buffer: [Byte] = []
            IETF.RFC.`7301`.ProtocolIdentifier.serialize(proto, into: &buffer)

            #expect(buffer == [Byte](repeating: Byte(0xFF), count: 1) + proto.rawValue)
        }

        @Test
        func `Each error of a protocol name says what is wrong`() {
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.Error.empty.description == "Protocol identifier cannot be empty")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.Error.tooLong(256).description == "Protocol identifier too long: 256 bytes (max 255)")
        }

        @Test
        func `Serialize protocol identifier`() {
            let proto = IETF.RFC.`7301`.ProtocolIdentifier.h2

            var buffer: [Byte] = []
            IETF.RFC.`7301`.ProtocolIdentifier.serialize(proto, into: &buffer)

            #expect(buffer.count == 3)
            #expect(buffer[0] == Byte(2))
            #expect(buffer[1] == Byte(0x68))
            #expect(buffer[2] == Byte(0x32))
        }
    }

    @Suite
    struct `Extension Tests` {
        @Test
        func `Create extension with protocols`() throws {
            let ext = try IETF.RFC.`7301`.Extension(protocols: [.h2, .http1_1])

            #expect(ext.protocols.count == 2)
            #expect(ext.selected == .h2)
        }

        @Test
        func `Reject empty protocol list`() {
            #expect(throws: IETF.RFC.`7301`.Extension.Error.self) {
                try IETF.RFC.`7301`.Extension(protocols: [])
            }
        }

        @Test
        func `Create server response`() {
            let ext = IETF.RFC.`7301`.Extension(selected: .h2)

            #expect(ext.protocols.count == 1)
            #expect(ext.selected == .h2)
        }

        @Test
        func `Convenience constructors`() {
            #expect(IETF.RFC.`7301`.Extension.http2.protocols.contains(.h2))
            #expect(IETF.RFC.`7301`.Extension.http2.protocols.contains(.http1_1))
            #expect(IETF.RFC.`7301`.Extension.http3.protocols == [.h3])
            #expect(IETF.RFC.`7301`.Extension.http1_1.protocols == [.http1_1])
        }

        @Test
        func `Serialize extension body`() throws {
            let ext = try IETF.RFC.`7301`.Extension(protocols: [.h2])

            var buffer: [Byte] = []
            IETF.RFC.`7301`.Extension.serialize(ext, into: &buffer)

            #expect(buffer.count == 5)

            #expect(buffer[0] == Byte(0))
            #expect(buffer[1] == Byte(3))

            #expect(buffer[2] == Byte(2))
            #expect(buffer[3] == Byte(0x68))
            #expect(buffer[4] == Byte(0x32))
        }

        @Test
        func `Serialize multiple protocols`() throws {
            let ext = try IETF.RFC.`7301`.Extension(protocols: [.h2, .http1_1])

            var buffer: [Byte] = []
            IETF.RFC.`7301`.Extension.serialize(ext, into: &buffer)

            #expect(buffer == [Byte(0), Byte(12), Byte(2)] + [Byte](utf8: "h2") + [Byte(8)] + [Byte](utf8: "http/1.1"))
        }

        @Test
        func `Extension data envelope is byte-identical to the pre-migration envelope form`() throws {
            let ext = try IETF.RFC.`7301`.Extension(protocols: [.h2])

            var buffer: [Byte] = []
            IETF.RFC.`9846`.Extension.Data.serialize(try ext.extensionData, into: &buffer)

            #expect(buffer == [Byte(0), Byte(16), Byte(0), Byte(5), Byte(0), Byte(3), Byte(2), Byte(0x68), Byte(0x32)])
        }

        @Test
        func `A list too long for the envelope is refused there`() throws {
            let name = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x61), count: 255))
            let last = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x62), count: 254))
            let ext = try IETF.RFC.`7301`.Extension(protocols: Array(repeating: name, count: 255) + [last])
            #expect(throws: IETF.RFC.`9846`.Extension.Data.Error.dataTooLong(65537)) { try ext.extensionData }
        }

        @Test
        func `Each error of the extension says what is wrong`() {
            let texts: [(IETF.RFC.`7301`.Extension.Error, String)] = [
                (.noProtocols, "ALPN extension requires at least one protocol"),
                (.tooLong(65792), "ALPN protocol list too long: 65792 bytes (max 65535)"),
                (.name(.empty), "ALPN protocol name invalid: Protocol identifier cannot be empty"), (.truncated, "ALPN extension body truncated"),
                (.trailingData(3), "ALPN extension body has 3 trailing byte(s)"),
            ]
            for (error, text) in texts { #expect(error.description == text) }
        }

        @Test
        func `Extension type is alpn`() throws {
            #expect(IETF.RFC.`7301`.Extension.extensionType == .alpn)
            #expect(IETF.RFC.`7301`.Extension.extensionType.rawValue == IETF.RFC.`7301`.extensionType)
            #expect(try IETF.RFC.`7301`.Extension.http2.extensionData.type == .alpn)
        }
    }

    @Suite
    struct `Extension Parse Tests` {
        @Test
        func `Parse single-protocol body`() throws {
            let body: [Byte] = [Byte(0), Byte(3), Byte(2), Byte(0x68), Byte(0x32)]

            let ext = try IETF.RFC.`7301`.Extension(binary: body)

            #expect(ext.protocols == [.h2])
            #expect(ext.selected == .h2)
        }

        @Test
        func `Round-trip multiple protocols`() throws {
            let original = try IETF.RFC.`7301`.Extension(protocols: [.h2, .http1_1])

            let parsed = try IETF.RFC.`7301`.Extension(binary: original.bytes)

            #expect(parsed == original)
        }

        @Test
        func `Round-trip server response`() throws {
            let original = IETF.RFC.`7301`.Extension(selected: .h3)

            let parsed = try IETF.RFC.`7301`.Extension(binary: original.bytes)

            #expect(parsed == original)
            #expect(parsed.selected == .h3)
        }

        @Test
        func `Reject empty list body`() {
            #expect(throws: IETF.RFC.`7301`.Extension.Error.noProtocols) {
                try IETF.RFC.`7301`.Extension(binary: [Byte(0), Byte(0)] as [Byte])
            }
        }

        @Test
        func `Reject protocol list longer than 65535 bytes`() throws {
            let name = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x61), count: 255))
            let protocols = Array(repeating: name, count: 257)
            #expect(throws: IETF.RFC.`7301`.Extension.Error.tooLong(65792)) {
                try IETF.RFC.`7301`.Extension(protocols: protocols)
            }
        }

        @Test
        func `Accept protocol list of exactly 65535 bytes`() throws {
            let name = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x61), count: 255))
            let last = try IETF.RFC.`7301`.ProtocolIdentifier(rawValue: Array(repeating: Byte(0x62), count: 254))
            let ext = try IETF.RFC.`7301`.Extension(protocols: Array(repeating: name, count: 255) + [last])
            #expect(ext.bytes.count == 65537)
            #expect(try IETF.RFC.`7301`.Extension(binary: ext.bytes) == ext)
        }

        @Test
        func `Reject zero-length protocol name`() {
            #expect(throws: IETF.RFC.`7301`.Extension.Error.name(.empty)) {
                try IETF.RFC.`7301`.Extension(binary: [Byte(0), Byte(1), Byte(0)] as [Byte])
            }
            #expect(throws: IETF.RFC.`7301`.Extension.Error.name(.empty)) {
                try IETF.RFC.`7301`.Extension(binary: [Byte(0), Byte(4), Byte(0), Byte(2), Byte(0x68), Byte(0x32)] as [Byte])
            }
            #expect(throws: IETF.RFC.`7301`.Extension.Error.truncated) {
                try IETF.RFC.`7301`.Extension(binary: [Byte(0), Byte(3), Byte(0), Byte(2), Byte(0x68)] as [Byte])
            }
        }

        @Test
        func `Reject truncated input`() {
            let full: [Byte] = [Byte(0), Byte(3), Byte(2), Byte(0x68), Byte(0x32)]
            for cut in (0..<full.count) {
                #expect(throws: IETF.RFC.`7301`.Extension.Error.truncated) {
                    try IETF.RFC.`7301`.Extension(binary: Array(full.prefix(cut)))
                }
            }
        }

        @Test
        func `Reject trailing data`() {
            #expect(throws: IETF.RFC.`7301`.Extension.Error.trailingData(1)) {
                try IETF.RFC.`7301`.Extension(binary: [Byte(0), Byte(3), Byte(2), Byte(0x68), Byte(0x32), Byte(0xFF)] as [Byte])
            }
        }
    }

    @Suite
    struct `Additional Protocols Tests` {
        @Test
        func `Transport protocols`() {
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.imap.description == "imap")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.pop3.description == "pop3")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.ftp.description == "ftp")
        }

        @Test
        func `WebRTC protocols`() {
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.webrtc.description == "webrtc")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.cWebrtc.description == "c-webrtc")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.stunTurn.description == "stun.turn")
        }

        @Test
        func `DNS protocols`() {
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.dot.description == "dot")
            #expect(IETF.RFC.`7301`.ProtocolIdentifier.doq.description == "doq")
        }
    }
}
