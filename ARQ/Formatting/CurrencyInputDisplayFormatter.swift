import Foundation

struct CurrencyInputDisplayFormatter {
    let locale: Locale

    private let formatter: NumberFormatter

    init(locale: Locale = .current) {
        self.locale = locale

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = locale
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 4

        self.formatter = formatter
    }

    func displayText(
        for amount: Decimal,
        currencyCode: String,
        scale: Int
    ) -> String {
        let value =
            formatter.string(
                from: amount as NSDecimalNumber
            ) ?? "0"

        return currencySymbol(for: currencyCode) + value
    }

    func currencySymbol(
        for currencyCode: String
    ) -> String {
        switch currencyCode {
        case "BRL":
            return "R$"

        case "EURC":
            return "€"

        default:
            return "$"
        }
    }
}
