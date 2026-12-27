internal import Binary

extension IETF.RFC.`7301`.Wire {
    static func appendLength16<Buffer: RangeReplaceableCollection>(
        _ length: Int64,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: length >> 8)))
        buffer.append(Byte(UInt8(truncatingIfNeeded: length)))
    }
}
