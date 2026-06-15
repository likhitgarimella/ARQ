protocol CurrenciesRepository: Sendable {
    func fetchCurrencies() async throws -> [Currency]
}
