struct FallbackCurrenciesRepository: CurrenciesRepository {
    func fetchCurrencies() async throws -> [Currency] {
        // Used when the remote currencies endpoint is unavailable
        [
            .ars,
            .brl,
            .cop,
            .eurc,
            .mxn
        ]
    }
}
