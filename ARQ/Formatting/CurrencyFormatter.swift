import Foundation

struct CurrencyFormatter {
    private static let largeAmountFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let smallAmountFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter
    }()

    private static let rateFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 4
        return formatter
    }()

    func format(
        _ amount: Decimal,
        currencyCode: String
    ) -> String {
        let formatter =
            amount >= 1
            ? Self.largeAmountFormatter
            : Self.smallAmountFormatter

        let formattedAmount =
            formatter.string(
                from: amount as NSDecimalNumber
            ) ?? "0"

        return "\(currencySymbol(for: currencyCode))\(formattedAmount)"
    }

    func formatRate(
        _ rate: ExchangeRate
    ) -> String {
        let formattedRate =
            Self.rateFormatter.string(
                from: rate.value as NSDecimalNumber
            ) ?? "0"

        return "1 \(rate.base.code) = \(formattedRate) \(rate.quote.code)"
    }

    private func currencySymbol(
        for code: String
    ) -> String {
        switch code {
        case "BRL":
            return "R$"

        case "EURC":
            return "€"

        default:
            return "$"
        }
    }
}
