import Foundation

enum CurrencyConverterError: Error {
    case unsupportedCurrencyPair
}

struct CurrencyConverter: Sendable {
    func convert(
        input: Money,
        using rate: ExchangeRate
    ) throws -> Money {
        guard
            input.currency == rate.base ||
            input.currency == rate.quote
        else {
            throw CurrencyConverterError
                .unsupportedCurrencyPair
        }

        if input.currency == rate.base {
            return Money(
                amount: input.amount * rate.value,
                currency: rate.quote
            )
        } else {
            return Money(
                amount: input.amount / rate.value,
                currency: rate.base
            )
        }
    }
}
