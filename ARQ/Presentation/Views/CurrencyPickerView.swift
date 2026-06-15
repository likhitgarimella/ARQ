import SwiftUI

struct CurrencyPickerView: View {
    let currencies: [CurrencyDisplayItem]
    let onSelect: (CurrencyDisplayItem) -> Void
    let selectedCurrency: CurrencyDisplayItem
    let onClose: () -> Void
    
    init(currencies: [CurrencyDisplayItem],
         selectedCurrency: CurrencyDisplayItem,
         onSelect: @escaping (CurrencyDisplayItem) -> Void,
         onClose: @escaping () -> Void) {
        self.currencies = currencies
        self.selectedCurrency = selectedCurrency
        self.onSelect = onSelect
        self.onClose = onClose
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: Constants.Layout.spacing) {
                header
                currencyListCard
            }
            .padding(.horizontal, Constants.Layout.horizontalPadding)
            .padding(.top, Constants.Layout.topPadding)
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("currencyPicker")
    }
    
    private var header: some View {
        HStack {
            Text("Choose currency")
                .font(.system(size: Constants.Typography.titleSize))
                .fontWeight(.medium)
            
            Spacer()
            
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.title2)
                    .foregroundStyle(.primary)
                    .frame(
                        width: Constants.Header.closeButtonSize,
                        height: Constants.Header.closeButtonSize
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("closeCurrencyPickerButton")
            .accessibilityHint("Dismisses the currency picker.")
        }
    }
    
    private var currencyListCard: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(currencies, id: \.code) { currency in
                    Button(action: { onSelect(currency) }) {
                        HStack(spacing: Constants.Row.spacing) {
                            Text(currency.flagEmoji)
                                .font(.system(size: Constants.Typography.flagEmojiSize))
                                .frame(
                                    width: Constants.Row.flagBadgeSize,
                                    height: Constants.Row.flagBadgeSize
                                )
                                .background(Color.bgPrimary)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: Constants.Row.flagBadgeCornerRadius)
                                )
                            
                            Text(currency.code)
                                .font(.system(size: Constants.Typography.rowTitleSize, weight: .semibold))
                            
                            Spacer()
                            
                            selectionIndicator(for: currency)
                        }
                        .frame(minHeight: Constants.Row.minimumHeight)
                        .contentShape(Rectangle())
                    }
                    .padding(.vertical, Constants.Row.verticalPadding)
                    .disabled(!currency.isAvailable)
                    .foregroundStyle(currency.isAvailable ? .primary : .secondary)
                    .accessibilityIdentifier(
                        "currency_\(currency.code)"
                    )
                    .accessibilityElement(children: .ignore)
                    .accessibilityValue(accessibilityValue(for: currency))
                    .accessibilityHint(accessibilityHint(for: currency))
                }
            }
            .padding(.horizontal, Constants.Card.horizontalPadding)
            .padding(.vertical, Constants.Card.verticalPadding)
        }
        .background(Color.bgSecondary)
        .clipShape(RoundedRectangle(cornerRadius: Constants.Card.cornerRadius))
    }
    
    @ViewBuilder
    private func selectionIndicator(for currency: CurrencyDisplayItem) -> some View {
        if currency.code == selectedCurrency.code {
            ZStack {
                Circle()
                    .fill(.green)
                    .frame(
                        width: Constants.SelectionIndicator.selectedSize,
                        height: Constants.SelectionIndicator.selectedSize
                    )

                Image(systemName: "checkmark")
                    .font(.system(size: Constants.Typography.checkmarkSize, weight: .bold))
                    .foregroundStyle(.white)
            }
        } else {
            Circle()
                .stroke(Color(.systemGray3), lineWidth: Constants.SelectionIndicator.lineWidth)
                .frame(
                    width: Constants.SelectionIndicator.unselectedSize,
                    height: Constants.SelectionIndicator.unselectedSize
                )
        }
    }
    
    private enum Constants {
        enum Layout {
            static let spacing: CGFloat = 16
            static let horizontalPadding: CGFloat = 16
            static let topPadding: CGFloat = 25
        }

        enum Header {
            static let closeButtonSize: CGFloat = 44
        }

        enum Card {
            static let horizontalPadding: CGFloat = 16
            static let verticalPadding: CGFloat = 9
            static let cornerRadius: CGFloat = 16
        }

        enum Row {
            static let spacing: CGFloat = 8
            static let verticalPadding: CGFloat = 11
            static let flagBadgeSize: CGFloat = 40
            static let flagBadgeCornerRadius: CGFloat = 10
            static let minimumHeight: CGFloat = 44
        }

        enum SelectionIndicator {
            static let selectedSize: CGFloat = 26
            static let unselectedSize: CGFloat = 24
            static let lineWidth: CGFloat = 2
        }

        enum Typography {
            static let titleSize: CGFloat = 24
            static let rowTitleSize: CGFloat = 16
            static let flagEmojiSize: CGFloat = 28
            static let checkmarkSize: CGFloat = 14
        }
    }

    private func accessibilityValue(for currency: CurrencyDisplayItem) -> String {
        if currency.code == selectedCurrency.code {
            return currency.isAvailable ? "Selected" : "Selected, unavailable"
        }

        return currency.isAvailable ? "Available" : "Unavailable"
    }

    private func accessibilityHint(for currency: CurrencyDisplayItem) -> String {
        currency.isAvailable ? "Double tap to select this currency." : "This currency is currently unavailable."
    }
}

#Preview {
    CurrencyPickerView(
        currencies: [
            .init(code: "COP", flagEmoji: "🇨🇴", isAvailable: true),
            .init(code: "ARS", flagEmoji: "🇦🇷", isAvailable: true),
            .init(code: "BRL", flagEmoji: "🇧🇷", isAvailable: false),
        ],
        selectedCurrency: .init(code: "COP", flagEmoji: "🇨🇴", isAvailable: true),
        onSelect: { _  in },
        onClose: {})
}
