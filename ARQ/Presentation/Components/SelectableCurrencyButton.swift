import SwiftUI

struct SelectableCurrencyButton: View {
    let currencyDisplayItem: CurrencyDisplayItem
    let isSelectable: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Text(currencyDisplayItem.flagEmoji)
                    .font(.system(size: 16, weight: .semibold))

                Text(currencyDisplayItem.code)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)

                if isSelectable {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 16))
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
        .disabled(!isSelectable)
        .accessibilityIdentifier(
            "currencyButton_\(currencyDisplayItem.code)"
        )
        .accessibilityLabel(
            currencyDisplayItem.accessibilityName
        )
        .accessibilityValue(
            isSelectable
            ? "Selectable"
            : "Fixed currency"
        )
        .accessibilityHint(
            isSelectable
            ? "Opens the currency picker."
            : "This currency cannot be changed."
        )
    }
}

#Preview {
    SelectableCurrencyButton(
        currencyDisplayItem: .init(
            code: "USDc",
            flagEmoji: "🇺🇸",
            isAvailable: true
        ),
        isSelectable: true,
        onTap: {}
    )
}
