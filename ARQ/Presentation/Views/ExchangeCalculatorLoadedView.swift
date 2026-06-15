import SwiftUI

struct ExchangeCalculatorLoadedView: View {
    @Namespace private var swapAnimation
    @State private var swapIconRotation: Double = 0
    
    let viewModel: ExchangeCalculatorViewModel
    
    var body: some View {
        ZStack {
            Color.bgPrimary
                .ignoresSafeArea()
            
            VStack(alignment: .leading) {
                header
                conversionBlock
                maximumInputFootnote
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .padding(.top, Constants.Layout.topPadding)
            .padding(.horizontal, Constants.Layout.horizontalPadding)
        }
        .sheet(
            isPresented: Binding(
                get: { viewModel.isCurrencySelectionPresented },
                set: { isPresented in
                    if !isPresented {
                        viewModel.closeCurrencySelection()
                    }
                }
            )
        ) {
            CurrencyPickerView(
                currencies: viewModel.displayCurrencies,
                selectedCurrency: viewModel.displaySelectedCurrency,
                onSelect: { selectedCurrency in
                    viewModel.selectCurrency(selectedCurrency)
                },
                onClose: { viewModel.closeCurrencySelection() }
            )
        }
        .accessibilityIdentifier("exchangeCalculatorScreen")
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: Constants.Layout.headerSpacing) {
            Text("Exchange Calculator")
                .font(.system(size: Constants.Typography.titleSize, weight: .bold))

            Text(viewModel.displaySelectedRate)
                .font(.system(size: Constants.Typography.rateSize, weight: .semibold))
                .foregroundStyle(Color.bgGreen)
                .accessibilityIdentifier("exchangeRateLabel")
                .accessibilityValue(viewModel.displaySelectedRate)
        }
        .padding(.bottom, Constants.Layout.headerBottomPadding)
    }
    
    private var conversionBlock: some View {
        ZStack {
            VStack(spacing: Constants.Layout.conversionSpacing) {
                topRow
                bottomRow
            }
            swapButton
        }
    }

    private var maximumInputFootnote: some View {
        Text(CurrencyInputLimit.displayMessage)
            .font(.system(size: Constants.Typography.footnoteSize, weight: .medium))
            .foregroundStyle(.secondary)
            .padding(.top, Constants.Layout.footnoteTopPadding)
            .accessibilityLabel("Maximum conversion amount")
            .accessibilityValue(CurrencyInputLimit.displayMessage)
    }
    
    private var topSide: ConversionSide {
        viewModel.topCurrency == .usdc ? .base : .quote
    }

    private var bottomSide: ConversionSide {
        viewModel.bottomCurrency == .usdc ? .base : .quote
    }
    
    private var topRow: some View {
        CurrencyInputRow(
            currencyDisplayItem: viewModel.displayTopCurrency,
            amount: viewModel.isTopActive ? viewModel.input.amount : viewModel.outputAmount,
            positionAccessibilityLabel: "Top row",
            isSelectable: viewModel.isTopSelectable,
            isActiveInput: viewModel.isTopActive,
            allowsAmount: { amount in
                viewModel.allowsInputAmount(
                    amount,
                    for: topSide
                )
            },
            onAmountChange: { newAmount in
                viewModel.updateInput(side: topSide, amount: newAmount)
            },
            onAmountTap: {
                viewModel.activateField(side: topSide)
            },
            onTap: { viewModel.openCurrencySelection() }
        )
        .matchedGeometryEffect(id: viewModel.displayTopCurrency.code, in: swapAnimation)
        .id(viewModel.topCurrency.code)
    }
    
    private var swapButton: some View {
        Button(action: {
            withAnimation(.linear(duration: Constants.SwapButton.rotationDuration)) {
                swapIconRotation += Constants.SwapButton.fullRotation
            }

            withAnimation(.snappy(duration: 0.28, extraBounce: 0)) {
                viewModel.swap()
            }
        }) {
            Image(systemName: "arrow.down")
                .font(.headline)
                .foregroundStyle(Color.bgSecondary)
                .rotationEffect(.degrees(swapIconRotation))
                .frame(
                    width: Constants.SwapButton.iconSize,
                    height: Constants.SwapButton.iconSize
                )
                .background(Color.bgGreen)
                .clipShape(Circle())
        }
        .accessibilityIdentifier("swapButton")
        .accessibilityLabel("Swap currencies")
        .accessibilityHint("Switches the top and bottom currencies.")
        .background {
            Circle()
                .fill(Color.bgPrimary)
                .frame(
                    width: Constants.SwapButton.haloSize,
                    height: Constants.SwapButton.haloSize
                )
        }
    }
    
    private var bottomRow: some View {
        CurrencyInputRow(
            currencyDisplayItem: viewModel.displayBottomCurrency,
            amount: viewModel.isBottomActive ? viewModel.input.amount : viewModel.outputAmount,
            positionAccessibilityLabel: "Bottom row",
            isSelectable: viewModel.isBottomSelectable,
            isActiveInput: viewModel.isBottomActive,
            allowsAmount: { amount in
                viewModel.allowsInputAmount(
                    amount,
                    for: bottomSide
                )
            },
            onAmountChange: { newAmount in
                viewModel.updateInput(side: bottomSide, amount: newAmount)
            },
            onAmountTap: {
                viewModel.activateField(side: bottomSide)
            },
            onTap: { viewModel.openCurrencySelection() }
        )
        .matchedGeometryEffect(id: viewModel.displayBottomCurrency.code, in: swapAnimation)
        .id(viewModel.bottomCurrency.code)
    }
    
    //MARK: - Constants
    
    private enum Constants {
        enum Layout {
            static let topPadding: CGFloat = 100
            static let horizontalPadding: CGFloat = 16
            static let headerSpacing: CGFloat = 8
            static let headerBottomPadding: CGFloat = 15
            static let conversionSpacing: CGFloat = 16
            static let footnoteTopPadding: CGFloat = 8
        }

        enum Typography {
            static let titleSize: CGFloat = 30
            static let rateSize: CGFloat = 20
            static let footnoteSize: CGFloat = 13
        }

        enum SwapButton {
            static let iconSize: CGFloat = 30
            static let haloSize: CGFloat = 40
            static let rotationDuration: Double = 0.22
            static let fullRotation: Double = 720
        }
    }
}

#Preview {
    @Previewable
    var viewModel = ExchangeCalculatorViewModel(
        ratesRepository: FakeRatesRepository(),
        currenciesRepository: FallbackCurrenciesRepository()
    )
    
    ExchangeCalculatorLoadedView(viewModel: viewModel)
        .task {
            await viewModel.load()
        }
}
