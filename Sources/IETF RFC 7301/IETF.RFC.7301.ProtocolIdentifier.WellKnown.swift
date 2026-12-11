import Byte

extension IETF.RFC.`7301`.ProtocolIdentifier {
    public static let http1_0 = Self(__unchecked: (), rawValue: [Byte](utf8: "http/1.0"))

    public static let http1_1 = Self(__unchecked: (), rawValue: [Byte](utf8: "http/1.1"))

    public static let h2 = Self(__unchecked: (), rawValue: [Byte](utf8: "h2"))

    public static let h2c = Self(__unchecked: (), rawValue: [Byte](utf8: "h2c"))

    public static let h3 = Self(__unchecked: (), rawValue: [Byte](utf8: "h3"))

    public static let spdy3_1 = Self(__unchecked: (), rawValue: [Byte](utf8: "spdy/3.1"))
}

extension IETF.RFC.`7301`.ProtocolIdentifier {
    public static let imap = Self(__unchecked: (), rawValue: [Byte](utf8: "imap"))

    public static let pop3 = Self(__unchecked: (), rawValue: [Byte](utf8: "pop3"))
}

extension IETF.RFC.`7301`.ProtocolIdentifier {
    public static let ftp = Self(__unchecked: (), rawValue: [Byte](utf8: "ftp"))

    public static let stunTurn = Self(__unchecked: (), rawValue: [Byte](utf8: "stun.turn"))

    public static let stunNatDiscovery = Self(__unchecked: (), rawValue: [Byte](utf8: "stun.nat-discovery"))

    public static let webrtc = Self(__unchecked: (), rawValue: [Byte](utf8: "webrtc"))

    public static let cWebrtc = Self(__unchecked: (), rawValue: [Byte](utf8: "c-webrtc"))

    public static let grpcExp = Self(__unchecked: (), rawValue: [Byte](utf8: "grpc-exp"))

    public static let dot = Self(__unchecked: (), rawValue: [Byte](utf8: "dot"))

    public static let doq = Self(__unchecked: (), rawValue: [Byte](utf8: "doq"))

    public static let mqtt = Self(__unchecked: (), rawValue: [Byte](utf8: "mqtt"))
}
