struct CurrenciesRepositoryWithFallback: CurrenciesRepository {
    private let primaryRepository: CurrenciesRepository
    private let fallbackRepository: CurrenciesRepository

    init(
        primaryRepository: CurrenciesRepository,
        fallbackRepository: CurrenciesRepository
    ) {
        self.primaryRepository = primaryRepository
        self.fallbackRepository = fallbackRepository
    }

    func fetchCurrencies() async throws -> [Currency] {
        do {
            return try await primaryRepository
                .fetchCurrencies()
        } catch {
            return try await fallbackRepository
                .fetchCurrencies()
        }
    }
}
