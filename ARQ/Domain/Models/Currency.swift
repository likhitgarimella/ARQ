struct Currency: Hashable, Equatable, Sendable {
    let code: String
}

// MARK: - Supported Currencies

extension Currency {
    static let usdc = Currency(code: "USDc")
    static let mxn = Currency(code: "MXN")
    static let ars = Currency(code: "ARS")
    static let cop = Currency(code: "COP")
    static let eurc = Currency(code: "EURC")
    static let brl = Currency(code: "BRL")
}

// MARK: - Display Configuration

extension Currency {
    var amountScale: Int {
        2
    }
    var rateScale: Int {
        4
    }
    var accessibilityName: String {
        switch self {
        case .usdc:
            return "USD Coin"

        case .mxn:
            return "Mexican peso"

        case .ars:
            return "Argentine peso"

        case .cop:
            return "Colombian peso"

        case .eurc:
            return "Euro Coin"

        case .brl:
            return "Brazilian real"

        default:
            return code
        }
    }
}
