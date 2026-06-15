struct CurrencyDisplayItemMapper: Sendable {
    func map(
        _ currency: Currency,
        availableRates: [ExchangeRate]
    ) -> CurrencyDisplayItem {
        CurrencyDisplayItem(
            code: currency.code,
            flagEmoji: flagEmoji(for: currency),
            isAvailable: hasRate(
                for: currency,
                in: availableRates
            )
        )
    }

    private func hasRate(
        for currency: Currency,
        in rates: [ExchangeRate]
    ) -> Bool {
        rates.contains {
            ($0.base == .usdc && $0.quote == currency) ||
            ($0.quote == .usdc && $0.base == currency)
        }
    }

    private func flagEmoji(
        for currency: Currency
    ) -> String {
        switch currency {
        case .mxn:
            return "🇲🇽"

        case .ars:
            return "🇦🇷"

        case .cop:
            return "🇨🇴"

        case .eurc:
            return "🇪🇺"

        case .brl:
            return "🇧🇷"

        case .usdc:
            return "🇺🇸"

        default:
            return "🏳️"
        }
    }
}
