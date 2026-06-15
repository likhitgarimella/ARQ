import Foundation
import Observation

enum ExchangeCalculatorViewState: Equatable, Sendable {
    case idle
    case loading
    case error(String)
    case loaded
}

@Observable
@MainActor
final class ExchangeCalculatorViewModel {
    private(set) var input: CalculatorInput = .init(amount: 0, side: .base)
    private(set) var viewState: ExchangeCalculatorViewState = .idle
    private(set) var isCurrencySelectionPresented = false

    private(set) var topCurrency: Currency = .usdc
    private(set) var bottomCurrency: Currency = .mxn

    var isLoaded: Bool {
        viewState == .loaded
    }

    var hasError: Bool {
        if case .error = viewState {
            return true
        }
        return false
    }

    var topSide: ConversionSide {
        topCurrency == .usdc ? .base : .quote
    }

    var bottomSide: ConversionSide {
        bottomCurrency == .usdc ? .base : .quote
    }

    var outputAmount: Decimal {
        guard let rate = activeRate else {
            return .zero
        }

        do {
            let inputMoney = Money(
                amount: input.amount,
                currency: inputCurrency(for: input.side)
            )

            let output = try currencyConverter.convert(
                input: inputMoney,
                using: rate
            )

            return normalized(
                output.amount,
                for: output.currency
            )
        } catch {
            return .zero
        }
    }

    var selectedCurrency: Currency {
        nonUSDCurrency
    }

    var displayCurrencies: [CurrencyDisplayItem] {
        availableCurrencies.map(makeDisplayItem)
    }

    var displaySelectedRate: String {
        guard let rate = activeRate else {
            return "N/A"
        }

        return currencyFormatter.formatRate(rate)
    }

    var displayTopCurrency: CurrencyDisplayItem {
        makeDisplayItem(for: .top)
    }

    var displayBottomCurrency: CurrencyDisplayItem {
        makeDisplayItem(for: .bottom)
    }

    var displaySelectedCurrency: CurrencyDisplayItem {
        makeDisplayItem(selectedCurrency)
    }

    var isTopActive: Bool {
        isRowActive(.top)
    }

    var isBottomActive: Bool {
        isRowActive(.bottom)
    }

    var isTopSelectable: Bool {
        isSelectable(.top)
    }

    var isBottomSelectable: Bool {
        isSelectable(.bottom)
    }

    private let ratesRepository: RatesRepository
    private let currenciesRepository: CurrenciesRepository

    private let currencyConverter = CurrencyConverter()
    private let displayItemMapper = CurrencyDisplayItemMapper()
    private let currencyFormatter = CurrencyFormatter()

    private var availableRates: [ExchangeRate] = []
    private var availableCurrencies: [Currency] = []

    private var activeRate: ExchangeRate? {
        rate(for: selectedCurrency)
    }

    init(
        ratesRepository: RatesRepository,
        currenciesRepository: CurrenciesRepository
    ) {
        self.ratesRepository = ratesRepository
        self.currenciesRepository = currenciesRepository
    }

    // MARK: - Lifecycle

    func load() async {
        guard viewState != .loading else {
            return
        }

        viewState = .loading

        do {
            let loadedData = try await loadCalculatorData()
            applyLoadedData(loadedData)
        } catch {
            viewState = .error(ErrorMessage.generic)
        }
    }

    // MARK: - User Actions

    func updateInput(
        side: ConversionSide,
        amount: Decimal
    ) {
        input = .init(
            amount: normalized(
                amount,
                for: inputCurrency(for: side)
            ),
            side: side
        )
    }

    func allowsInputAmount(
        _ amount: Decimal,
        for side: ConversionSide
    ) -> Bool {
        guard amount >= .zero else {
            return false
        }

        switch side {
        case .base:
            return CurrencyInputLimit.allowsUsdEquivalent(amount)

        case .quote:
            return allowsQuoteInputAmount(amount)
        }
    }

    func activateField(side: ConversionSide) {
        guard side != input.side else {
            return
        }

        input = .init(
            amount: normalized(
                outputAmount,
                for: inputCurrency(for: side)
            ),
            side: side
        )
    }

    func selectCurrency(_ item: CurrencyDisplayItem) {
        guard item.isAvailable else {
            return
        }

        let preservedUsdAmount =
            preservedUsdAmountForCurrencySelection()

        updateSelectedCurrency(
            to: Currency(code: item.code)
        )

        restoreQuoteInput(
            preservedUsdAmount: preservedUsdAmount
        )

        closeCurrencySelection()
    }

    func openCurrencySelection() {
        isCurrencySelectionPresented = true
    }

    func closeCurrencySelection() {
        isCurrencySelectionPresented = false
    }

    func swap() {
        Swift.swap(
            &topCurrency,
            &bottomCurrency
        )

        input = .init(
            amount: normalized(
                input.amount,
                for: inputCurrency(for: input.side)
            ),
            side: input.side
        )
    }

    // MARK: - Loading

    private func loadCalculatorData() async throws
    -> (currencies: [Currency], rates: [ExchangeRate]) {
        let currencies =
            try await currenciesRepository.fetchCurrencies()

        let rates =
            try await ratesRepository.fetchRates(
                for: currencies
            )

        return (
            currencies: currencies,
            rates: rates
        )
    }

    private func applyLoadedData(
        _ data: (
            currencies: [Currency],
            rates: [ExchangeRate]
        )
    ) {
        availableCurrencies = data.currencies
        availableRates = data.rates

        topCurrency = .usdc

        guard let firstAvailableCurrency =
            firstAvailableCurrencyWithRate()
        else {
            viewState = .error(
                ErrorMessage.noCurrencies
            )

            return
        }

        bottomCurrency = firstAvailableCurrency
        viewState = .loaded
    }

    private func firstAvailableCurrencyWithRate() -> Currency? {
        availableCurrencies.first(where: hasRate)
    }

    // MARK: - Presentation

    private func makeDisplayItem(
        _ currency: Currency
    ) -> CurrencyDisplayItem {
        displayItemMapper.map(
            currency,
            availableRates: availableRates
        )
    }

    private func makeDisplayItem(
        for row: CurrencyRowPosition
    ) -> CurrencyDisplayItem {
        makeDisplayItem(currency(for: row))
    }

    private func isRowActive(
        _ row: CurrencyRowPosition
    ) -> Bool {
        isActive(currency(for: row))
    }

    private func isSelectable(
        _ row: CurrencyRowPosition
    ) -> Bool {
        currency(for: row) != .usdc
    }

    // MARK: - Currency State

    private var nonUSDCurrency: Currency {
        topCurrency == .usdc
            ? bottomCurrency
            : topCurrency
    }

    private func currency(
        for row: CurrencyRowPosition
    ) -> Currency {
        switch row {
        case .top:
            return topCurrency

        case .bottom:
            return bottomCurrency
        }
    }

    private func isActive(
        _ currency: Currency
    ) -> Bool {
        switch input.side {
        case .base:
            return currency == .usdc

        case .quote:
            return currency == selectedCurrency
        }
    }

    private func inputCurrency(
        for side: ConversionSide
    ) -> Currency {
        side == .base
            ? .usdc
            : selectedCurrency
    }

    private func updateSelectedCurrency(
        to currency: Currency
    ) {
        if topCurrency == .usdc {
            bottomCurrency = currency
        } else {
            topCurrency = currency
        }
    }

    // MARK: - Rates

    private func rate(
        for currency: Currency
    ) -> ExchangeRate? {
        availableRates.first {
            ($0.base == .usdc && $0.quote == currency) ||
            ($0.quote == .usdc && $0.base == currency)
        }
    }

    private func hasRate(
        for currency: Currency
    ) -> Bool {
        rate(for: currency) != nil
    }

    private func allowsQuoteInputAmount(
        _ amount: Decimal
    ) -> Bool {
        guard let rate = activeRate else {
            return false
        }

        do {
            let quoteMoney = Money(
                amount: amount,
                currency: selectedCurrency
            )

            let usdEquivalent =
                try currencyConverter.convert(
                    input: quoteMoney,
                    using: rate
                )

            return CurrencyInputLimit
                .allowsUsdEquivalent(
                    usdEquivalent.amount
                )
        } catch {
            return false
        }
    }

    private func normalized(
        _ amount: Decimal,
        for currency: Currency
    ) -> Decimal {
        max(.zero, amount)
            .rounded(scale: currency.amountScale)
    }

    private func preservedUsdAmountForCurrencySelection() -> Decimal? {
        input.side == .quote ? outputAmount : nil
    }

    private func restoreQuoteInput(
        preservedUsdAmount: Decimal?
    ) {
        guard let preservedUsdAmount else {
            return
        }

        input = .init(
            amount: normalized(
                quoteAmount(
                    forUSD: preservedUsdAmount
                ),
                for: selectedCurrency
            ),
            side: .quote
        )
    }

    private func quoteAmount(
        forUSD amount: Decimal
    ) -> Decimal {
        guard let rate = activeRate else {
            return .zero
        }

        do {
            let usdMoney = Money(
                amount: amount,
                currency: .usdc
            )

            let output =
                try currencyConverter.convert(
                    input: usdMoney,
                    using: rate
                )

            return output.amount
        } catch {
            return .zero
        }
    }
}

private extension ExchangeCalculatorViewModel {
    enum CurrencyRowPosition {
        case top
        case bottom
    }

    enum ErrorMessage {
        static let generic =
            "Check your connection and try again."

        static let noCurrencies =
            "No currencies are available right now."
    }
}
