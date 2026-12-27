extension IETF.RFC.`7301`.Wire {
    enum Error: Swift.Error, Sendable, Equatable {
        case truncated

        case trailingData(_ remaining: Int)
    }
}
