import SwiftUI

struct CurrencyInputRow: View {
    let currencyDisplayItem: CurrencyDisplayItem
    let amount: Decimal
    let positionAccessibilityLabel: String
    let isSelectable: Bool
    let isActiveInput: Bool
    let allowsAmount: (Decimal) -> Bool
    let onAmountChange: (Decimal) -> Void
    let onAmountTap: () -> Void
    let onTap: () -> Void

    @State private var shakeTrigger: CGFloat = 0
   
    var body: some View {
        HStack(alignment: .center, spacing: Constants.Layout.spacing) {
            SelectableCurrencyButton(
                currencyDisplayItem: currencyDisplayItem,
                isSelectable: isSelectable,
                onTap: onTap
            )
            .fixedSize(horizontal: true, vertical: false)
            .layoutPriority(1)

            CurrencyAmountTextField(
                amount: amount,
                currencyCode: currencyDisplayItem.code,
                accessibilityLabel: "\(positionAccessibilityLabel) amount, \(currencyDisplayItem.accessibilityName)",
                isFocused: isActiveInput,
                allowsAmount: allowsAmount,
                onAmountChange: onAmountChange,
                onFocusChange: handleFocusChange,
                onLimitExceeded: triggerShake
            )
            .frame(height: Constants.Layout.textFieldHeight)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, Constants.Layout.horizontalPadding)
        .padding(.vertical, Constants.Layout.verticalPadding)
        .frame(maxWidth: .infinity)
        .background(Color.bgSecondary)
        .clipShape(
            RoundedRectangle(
                cornerRadius: Constants.Appearance.cornerRadius
            )
        )
        .contentShape(Rectangle())
        .modifier(
            ShakeEffect(
                animatableData: shakeTrigger
            )
        )
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(
            positionAccessibilityLabel == "Top row"
            ? "topCurrencyRow"
            : "bottomCurrencyRow"
        )
    }

    private func handleFocusChange(_ isFocused: Bool) {
        guard isFocused else {
            return
        }

        onAmountTap()
    }

    @MainActor
    private func triggerShake() {
        withAnimation(.easeInOut(duration: Constants.Animation.shakeDuration)) {
            shakeTrigger += 1
        }
    }

    private enum Constants {
        enum Layout {
            static let spacing: CGFloat = 2
            static let horizontalPadding: CGFloat = 16
            static let verticalPadding: CGFloat = 12
            static let textFieldHeight: CGFloat = 22
        }

        enum Appearance {
            static let cornerRadius: CGFloat = 16
        }

        enum Animation {
            static let shakeDuration: Double = 0.32
        }
    }
}

#Preview {
    CurrencyInputRow(
        currencyDisplayItem: .init(code: "USDc", flagEmoji: "🇺🇸", isAvailable: true),
        amount: 64000,
        positionAccessibilityLabel: "Top row",
        isSelectable: true,
        isActiveInput: true,
        allowsAmount: { _ in true },
        onAmountChange: { _ in },
        onAmountTap: { },
        onTap: { }
    )
}
