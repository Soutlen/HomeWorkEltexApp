//
//  P2PTestHelper.swift
//  CryptoCoreAppTests
//
//  Created by Евгений Глоба on 5/25/26.
//

import XCTest
@testable import CryptoCoreApp

enum P2PTestFixtures {
    static func offer(
        id: String = "offer-1",
        sellerName: String = "Seller",
        pair: P2PPair = .usdRub,
        rate: Double = 90,
        reserve: Double = 10_000) -> P2POffer {
            P2POffer(
                id: id,
                sellerName: sellerName,
                pair: pair,
                rate: rate,
                reserve: reserve
            )
    }
    
    static func ratesEnvelope() -> CoinbaseRatesEnvelope {
        CoinbaseRatesEnvelope(
            data: CoinbaseRatesData(
                currency: "BTC",
                rates: [
                    "USD": "30000",
                    "RUB": "2700000",
                    "ETH": "15"
                ]
            )
        )
    }
}


final class MockRatesGateway: RatesGatewayProtocol {
    var result: Result<CoinbaseRatesEnvelope, NetworkError> = .failure(.unknown)
    private(set) var fetchRatesCallCount = 0
    
    func fetchRates(
        completion: @escaping (Result<CoinbaseRatesEnvelope, NetworkError>) -> Void
    ) {
        fetchRatesCallCount += 1
        completion(result)
    }
}

final class MockOfferBuilder: OfferBuilderProtocol {
    let offers: [P2POffer]
    private(set) var receivedPair: P2PPair?
    
    init(offers: [P2POffer]) {
        self.offers = offers
    }
    
    func buildOffers(
        pair: P2PPair,
        rates: [CurrencyCode: Double]
    ) -> [P2POffer] {
        receivedPair = pair
        return offers
    }
}

final class MockExchangeService: ExchangeServiceProtocol {
    func exchange(
        amountSend: Double,
        offer: P2POffer,
        wallet: Wallet,
        completion: @escaping (Result<Void, ExchangeError>) -> Void
    ) {
        completion(.success(()))
    }
}

final class MockApiRequest: ApiRequestProtocol {
    private(set) var fetchCallCount = 0
    var result: Any?
    
    func fetch<E: Endpoint, Response: Decodable>(
        _ endpoint: E,
        as responseType: Response.Type,
        completion: @escaping (Result<Response, NetworkError>) -> Void
    ) {
        fetchCallCount += 1
        if let typedResult = result as? Result<Response, NetworkError> {
            completion(typedResult)
        } else {
            completion(.failure(.unknown))
        }
    }
}

private var retainedRepositories: [AnyObject] = []

func retainForTestLifetime(_ object: AnyObject) {
    retainedRepositories.append(object)
}
