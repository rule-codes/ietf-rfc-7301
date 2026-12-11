internal import Binary

extension IETF.RFC.`7301`.Wire {
    struct Reader {
        private let bytes: [Byte]

        private(set) var index: Int

        init(_ bytes: [Byte]) {
            self.bytes = bytes
            self.index = 0
        }
    }
}

extension IETF.RFC.`7301`.Wire.Reader {
    var remaining: Int { bytes.count - index }

    var isAtEnd: Bool { index >= bytes.count }

    mutating func byte() throws(IETF.RFC.`7301`.Wire.Error) -> UInt8 {
        guard index < bytes.count else { throw .truncated }
        defer { index += 1 }
        return bytes[index].bitPattern
    }

    mutating func uint16() throws(IETF.RFC.`7301`.Wire.Error) -> UInt16 {
        let hi = try byte()
        let lo = try byte()
        return (UInt16(hi) << 8) | UInt16(lo)
    }

    mutating func take(_ count: Int) throws(IETF.RFC.`7301`.Wire.Error) -> [Byte] {
        guard count >= 0 else { throw .lengthOverflow }
        guard remaining >= count else { throw .truncated }
        let slice = bytes[index..<index + count]
        index += count
        return Array(slice)
    }

    mutating func vector8() throws(IETF.RFC.`7301`.Wire.Error) -> [Byte] {
        let count = Int(try byte())
        return try take(count)
    }

    mutating func vector16() throws(IETF.RFC.`7301`.Wire.Error) -> [Byte] {
        let count = Int(try uint16())
        return try take(count)
    }

    func expectEnd() throws(IETF.RFC.`7301`.Wire.Error) {
        guard isAtEnd else { throw .trailingData(remaining) }
    }
}
