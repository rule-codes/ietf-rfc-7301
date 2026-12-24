#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Binary
    import IETF_RFC_7301
    import Testing

    extension Allocations {
        static let selectedProtocol = IETF.RFC.`7301`.ProtocolIdentifier.http1_1

        static let alpnBytes: [Byte] = [0x00, 0x09, 0x08, 0x68, 0x74, 0x74, 0x70, 0x2F, 0x31, 0x2E, 0x31]
            .map(Byte.init(bitPattern:))

        @Test
        func `Extension.init(selected:) builds its one-element protocol list`() {
            Self.record("IETF.RFC.`7301`.Extension.init(selected:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`7301`.Extension(selected: Self.selectedProtocol))
            }
        }

        @Test
        func `Extension.serialize(_:into:) writes into the caller's buffer`() {
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record("IETF.RFC.`7301`.Extension.serialize(_:into:)", expected: 0) {
                buffer.removeAll(keepingCapacity: true)
                IETF.RFC.`7301`.Extension.serialize(.http2, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `Extension.extensionData makes the bytes it holds`() {
            Self.record("IETF.RFC.`7301`.Extension.extensionData", expected: 1) {
                do throws(IETF.RFC.`8446`.Extension.Data.Error) { Benchmark.consume(try IETF.RFC.`7301`.Extension.http2.extensionData) } catch { Issue.record(error) }
            }
        }

        @Test
        func `Extension.init(binary:) builds the protocol list it parses`() {
            Self.record("IETF.RFC.`7301`.Extension.init(binary:)", expected: 4) {
                do {
                    Benchmark.consume(try IETF.RFC.`7301`.Extension(binary: Self.alpnBytes))
                } catch {}
            }
        }

        @Test
        func `ProtocolIdentifier.init(_:) keeps the bytes of its text`() {
            Self.record("IETF.RFC.`7301`.ProtocolIdentifier.init(_:)", expected: 1) {
                do throws(IETF.RFC.`7301`.ProtocolIdentifier.Error) {
                    Benchmark.consume(try IETF.RFC.`7301`.ProtocolIdentifier("h2"))
                } catch { Issue.record(error) }
            }
        }
    }
#endif
