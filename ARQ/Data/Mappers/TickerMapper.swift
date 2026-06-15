import Foundation

enum TickerMapperError: Error {
    case invalidBook
    case invalidAsk
    case invalidBid
    case nonPositiveRate
}

struct TickerMapper {
    private let rateCalculator: TickerRateCalculator

    init(
        rateCalculator: TickerRateCalculator
    ) {
        self.rateCalculator = rateCalculator
    }

    func convert(
        dto: TickerDTO
    ) throws -> ExchangeRate {
        let currencyCodes =
            dto.book.components(
                separatedBy: "_"
            )

        guard currencyCodes.count == 2 else {
            throw TickerMapperError.invalidBook
        }

        guard let ask = Decimal(string: dto.ask)
        else {
            throw TickerMapperError.invalidAsk
        }

        guard let bid = Decimal(string: dto.bid)
        else {
            throw TickerMapperError.invalidBid
        }

        let baseCurrency =
            Currency(
                code: canonicalCode(
                    currencyCodes[0]
                )
            )

        let quoteCurrency =
            Currency(
                code: canonicalCode(
                    currencyCodes[1]
                )
            )

        let rate =
            rateCalculator.calculateRate(
                ask: ask,
                bid: bid
            )

        guard rate > .zero else {
            throw TickerMapperError.nonPositiveRate
        }

        return ExchangeRate(
            base: baseCurrency,
            quote: quoteCurrency,
            value: rate
        )
    }

    private func canonicalCode(
        _ rawCode: String
    ) -> String {
        switch rawCode.lowercased() {
        case "usdc":
            return "USDc"
        default:
            return rawCode.uppercased()
        }
    }
}
