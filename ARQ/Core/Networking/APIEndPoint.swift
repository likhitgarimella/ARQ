import Foundation

enum APIEndpoint {
    private static let scheme = "https"
    private static let host = "api.dolarapp.dev"

    case tickers(currencies: String)
    case currencies

    var urlRequest: URLRequest {
        switch self {
        case .tickers(let currencies):
            return makeRequest(
                path: "/v1/tickers",
                queryItems: [
                    URLQueryItem(
                        name: "currencies",
                        value: currencies
                    )
                ]
            )

        case .currencies:
            return makeRequest(
                path: "/v1/tickers-currencies"
            )
        }
    }

    private func makeRequest(
        path: String,
        queryItems: [URLQueryItem] = []
    ) -> URLRequest {
        var components = URLComponents()
        components.scheme = Self.scheme
        components.host = Self.host
        components.path = path
        components.queryItems =
            queryItems.isEmpty
            ? nil
            : queryItems

        guard let url = components.url else {
            preconditionFailure(
                "Failed to create URL for path: \(path)"
            )
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        return request
    }
}
