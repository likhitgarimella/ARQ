struct CurrencyDisplayItem: Equatable, Hashable, Sendable {
    let code: String
    let flagEmoji: String
    let isAvailable: Bool
}

extension CurrencyDisplayItem {
    var accessibilityName: String {
        Currency(code: code)
            .accessibilityName
    }
}
