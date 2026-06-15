import SwiftUI
import UIKit

struct CurrencyAmountTextField: UIViewRepresentable {
    let amount: Decimal
    let currencyCode: String
    let accessibilityLabel: String
    let isFocused: Bool
    let allowsAmount: (Decimal) -> Bool
    let onAmountChange: (Decimal) -> Void
    let onFocusChange: (Bool) -> Void
    let onLimitExceeded: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField(frame: .zero)
        textField.delegate = context.coordinator
        textField.keyboardType = .decimalPad
        textField.textAlignment = .right
        textField.adjustsFontForContentSizeCategory = true
        textField.font = UIFontMetrics(forTextStyle: .title2)
            .scaledFont(for: .systemFont(ofSize: 18, weight: .bold)
        )
        textField.textColor = .label
        textField.tintColor = .systemBlue
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        textField.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingDidBegin(_:)),
            for: .editingDidBegin
        )
        textField.addTarget(
            context.coordinator,
            action: #selector(Coordinator.editingDidEnd(_:)),
            for: .editingDidEnd
        )
        textField.text = context.coordinator.displayText(for: amount)
        textField.accessibilityTraits.insert(.updatesFrequently)
        textField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return textField
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.parent = self

        if isFocused, !uiView.isFirstResponder {
            uiView.becomeFirstResponder()
        } else if !isFocused, uiView.isFirstResponder {
            uiView.resignFirstResponder()
        }

        if !uiView.isFirstResponder {
            let displayText = context.coordinator.displayText(for: amount)
            if uiView.text != displayText {
                uiView.text = displayText
            }
        }

        uiView.accessibilityLabel = accessibilityLabel
        uiView.accessibilityValue = context.coordinator.displayText(for: amount)
        uiView.accessibilityHint = "Double tap to edit the amount."
        if accessibilityLabel.contains("Top row") {
            uiView.accessibilityIdentifier = "topAmountField"
        } else {
            uiView.accessibilityIdentifier = "bottomAmountField"
        }
    }

}

extension CurrencyAmountTextField {
    final class Coordinator: NSObject, UITextFieldDelegate {

        var parent: CurrencyAmountTextField

        private let displayLocale = Locale(identifier: "en_US")
        private let keyboardLocale = Locale.current
        private lazy var displayFormatter = CurrencyInputDisplayFormatter(locale: displayLocale)
        private lazy var editingNormalizer = CurrencyInputEditingNormalizer(
            displayLocale: displayLocale,
            keyboardLocale: keyboardLocale
        )
        private var isApplyingChange = false

        init(parent: CurrencyAmountTextField) {
            self.parent = parent
        }
        
        private lazy var integerFormatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.locale = displayLocale
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            return formatter
        }()

        func textField(
            _ textField: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            let currentText = textField.text ?? currencySymbol
            let normalizedReplacement = editingNormalizer.normalizedReplacementString(string)
            let updatedText = (currentText as NSString).replacingCharacters(
                in: range,
                with: normalizedReplacement
            )
            let formatted = formattedEditingResult(for: updatedText)

            guard parent.allowsAmount(formatted.amount) else {
                parent.onLimitExceeded()
                moveCaretToEnd(of: textField)
                return false
            }

            isApplyingChange = true
            textField.text = formatted.text
            moveCaretToEnd(of: textField)
            isApplyingChange = false

            parent.onAmountChange(formatted.amount)
            return false
        }

        @objc func editingDidBegin(_ textField: UITextField) {
            if (textField.text ?? "").isEmpty {
                textField.text = currencySymbol
            }

            moveCaretToEnd(of: textField)
            parent.onFocusChange(true)
        }

        @objc func editingDidEnd(_ textField: UITextField) {
            textField.text = displayText(for: parent.amount)
            parent.onFocusChange(false)
        }

        func displayText(for amount: Decimal) -> String {
            displayFormatter.displayText(for: amount, currencyCode: parent.currencyCode, scale: scale)
        }

        private var currencySymbol: String {
            displayFormatter.currencySymbol(for: parent.currencyCode)
        }

        private var decimalSeparator: String {
            displayLocale.decimalSeparator ?? "."
        }

        private var groupingSeparator: String {
            displayLocale.groupingSeparator ?? ","
        }

        private var scale: Int {
            Currency(code: parent.currencyCode).amountScale
        }

        private func formattedEditingResult(for input: String) -> (text: String, amount: Decimal) {
            let components = sanitizedComponents(from: input)
            let text = formattedText(from: components)
            let amount = decimalAmount(from: components)
            return (text, amount)
        }

        private func sanitizedComponents(from input: String) -> SanitizedComponents {
            let strippedText = input
                .replacingOccurrences(of: currencySymbol, with: "")
                .replacingOccurrences(of: groupingSeparator, with: "")
                .replacingOccurrences(of: "\u{00A0}", with: "")
                .replacingOccurrences(of: " ", with: "")

            var integerDigits = ""
            var fractionDigits = ""
            var hasDecimalSeparator = false

            for scalar in strippedText.unicodeScalars {
                let character = String(scalar)

                if CharacterSet.decimalDigits.contains(scalar) {
                    if hasDecimalSeparator {
                        guard fractionDigits.count < scale else { continue }
                        fractionDigits.append(character)
                    } else {
                        integerDigits.append(character)
                    }
                } else if character == decimalSeparator, !hasDecimalSeparator {
                    hasDecimalSeparator = true
                }
            }

            let trimmedIntegerDigits = trimmedLeadingZeroes(from: integerDigits)

            return SanitizedComponents(
                integerDigits: trimmedIntegerDigits,
                fractionDigits: fractionDigits,
                hasDecimalSeparator: hasDecimalSeparator
            )
        }

        private func trimmedLeadingZeroes(from digits: String) -> String {
            let trimmed = String(digits.drop(while: { $0 == "0" }))
            return trimmed.isEmpty ? "" : trimmed
        }

        private func formattedText(from components: SanitizedComponents) -> String {
            let formattedInteger = formattedIntegerPart(from: components.integerDigits)
            var result = currencySymbol + formattedInteger

            if components.hasDecimalSeparator {
                result += decimalSeparator + components.fractionDigits
            }

            return result
        }

        private func formattedIntegerPart(
            from digits: String
        ) -> String {
            let digitsToFormat =
                digits.isEmpty
                ? "0"
                : digits

            let number =
                NSDecimalNumber(
                    string: digitsToFormat
                )

            return integerFormatter.string(
                from: number
            ) ?? digitsToFormat
        }

        private func decimalAmount(from components: SanitizedComponents) -> Decimal {
            let integer = components.integerDigits.isEmpty ? "0" : components.integerDigits
            let normalizedFraction = components.fractionDigits

            let normalizedString: String
            if components.hasDecimalSeparator, !normalizedFraction.isEmpty {
                normalizedString = integer + "." + normalizedFraction
            } else {
                normalizedString = integer
            }

            return Decimal(string: normalizedString, locale: Locale(identifier: "en_US_POSIX")) ?? 0
        }

        private func moveCaretToEnd(of textField: UITextField) {
            guard !isApplyingChange else { return }
            let endPosition = textField.endOfDocument
            textField.selectedTextRange = textField.textRange(from: endPosition, to: endPosition)
        }

        private struct SanitizedComponents: Sendable {
            let integerDigits: String
            let fractionDigits: String
            let hasDecimalSeparator: Bool
        }
    }
}
