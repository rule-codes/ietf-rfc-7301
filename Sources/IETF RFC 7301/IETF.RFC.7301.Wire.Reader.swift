internal import Binary

extension IETF.RFC.`7301`.Wire {
    struct Reader {
        private var rest: ArraySlice<Byte>

        init(_ bytes: ArraySlice<Byte>) {
            self.rest = bytes
        }
    }
}

extension IETF.RFC.`7301`.Wire.Reader {
    var isAtEnd: Bool { rest.isEmpty }

    mutating func byte() throws(IETF.RFC.`7301`.Wire.Error) -> UInt8 {
        guard let byte = rest.popFirst() else { throw .truncated }
        return byte.bitPattern
    }

    mutating func uint16() throws(IETF.RFC.`7301`.Wire.Error) -> UInt16 {
        let hi = try byte()
        let lo = try byte()
        return (UInt16(hi) << 8) | UInt16(lo)
    }

    mutating func take(_ count: UInt16) throws(IETF.RFC.`7301`.Wire.Error) -> ArraySlice<Byte> {
        guard rest.count >= Int(count) else { throw .truncated }
        defer { rest = rest.dropFirst(Int(count)) }
        return rest.prefix(Int(count))
    }

    mutating func vector8() throws(IETF.RFC.`7301`.Wire.Error) -> ArraySlice<Byte> {
        try take(UInt16(try byte()))
    }

    mutating func vector16() throws(IETF.RFC.`7301`.Wire.Error) -> ArraySlice<Byte> {
        try take(try uint16())
    }

    func expectEnd() throws(IETF.RFC.`7301`.Wire.Error) {
        guard isAtEnd else { throw .trailingData(rest.count) }
    }
}
