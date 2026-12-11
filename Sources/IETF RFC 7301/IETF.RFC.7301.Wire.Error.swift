extension IETF.RFC.`7301`.Wire {
    enum Error: Swift.Error, Sendable, Equatable {
        case truncated

        case lengthOverflow

        case trailingData(_ remaining: Int)
    }
}
