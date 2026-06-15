import Foundation

struct CurrencyInputEditingNormalizer: Sendable {
    let displayLocale: Locale
    let keyboardLocale: Locale

    func normalizedReplacementString(
        _ string: String
    ) -> String {
        guard
            let displaySeparator = displayLocale.decimalSeparator,
            let keyboardSeparator = keyboardLocale.decimalSeparator,
            displaySeparator != keyboardSeparator
        else {
            return string
        }

        return string.replacingOccurrences(
            of: keyboardSeparator,
            with: displaySeparator
        )
    }
}
