import SwiftUI

@main
struct ARQApp: App {
    var body: some Scene {
        WindowGroup {
            ExchangeCalculatorView(viewModel: makeViewModel())
        }
    }
    
    private func makeViewModel() -> ExchangeCalculatorViewModel {
        let httpClient = URLSessionHTTPClient()
        let ratesRepository = RemoteRatesRepository(
            httpClient: httpClient,
            mapper: TickerMapper(rateCalculator: MidRateCalculator())
        )
        let currenciesRepository = CurrenciesRepositoryWithFallback(
            primaryRepository: RemoteCurrenciesRepository(httpClient: httpClient),
            fallbackRepository: FallbackCurrenciesRepository()
        )
        return ExchangeCalculatorViewModel(
            ratesRepository: ratesRepository,
            currenciesRepository: currenciesRepository
        )
    }
}
