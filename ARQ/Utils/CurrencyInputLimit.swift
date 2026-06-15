import Foundation

enum CurrencyInputLimit {
    static let maximumUsdEquivalent =
        Decimal(string: "999999999")!

    static var displayMessage: String {
        "Maximum amount: \(formattedMaximumUsdEquivalent) \(Currency.usdc.code) equivalent"
    }

    static func allowsUsdEquivalent(
        _ amount: Decimal
    ) -> Bool {
        amount <= maximumUsdEquivalent
    }

    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()

        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US")
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2

        return formatter

    }()

    private static var formattedMaximumUsdEquivalent: String {
        let formatted =
            formatter.string(
                from: maximumUsdEquivalent as NSDecimalNumber
            ) ?? "999,999,999"

        return "$\(formatted)"
    }
}
