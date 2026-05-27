//
//  P2PRepositoryTests.swift
//  CryptoCoreAppTests
//
//  Created by Евгений Глоба on 5/25/26.
//

import XCTest
@testable import CryptoCoreApp

final class P2PRepositoryTests: XCTestCase {
    func testBalances_returnsWalletBalancesForPair() {
        let wallet = Wallet(initialBalances: [.usd: 100, .rub: 5000])

        let sut = P2PRepository(
            ratesGateway: MockRatesGateway(),
            offerBuilder: MockOfferBuilder(offers: []),
            wallet: wallet,
            exchangeService: MockExchangeService()
        )

        retainForTestLifetime(sut)

        let balances = sut.balances(for: .usdRub)

        XCTAssertEqual(balances.send, 100)
        XCTAssertEqual(balances.receive, 5000)
    }

    func testFetchOffers_whenRatesLoaded_returnsOffers() {
        let gateway = MockRatesGateway()
        gateway.result = .success(P2PTestFixtures.ratesEnvelope())

        let offer = P2PTestFixtures.offer()
        let offerBuilder = MockOfferBuilder(offers: [offer])

        let sut = P2PRepository(
            ratesGateway: gateway,
            offerBuilder: offerBuilder,
            wallet: Wallet(initialBalances: [:]),
            exchangeService: MockExchangeService()
        )

        retainForTestLifetime(sut)

        let expectation = expectation(description: "fetch offers")

        sut.fetchOffers(for: .usdRub) { result in
            
            guard case .success(let data) = result else {
                return XCTFail("Expected success")
            }

            XCTAssertEqual(data.offers, [offer])
            XCTAssertEqual(gateway.fetchRatesCallCount, 1)
            XCTAssertEqual(offerBuilder.receivedPair, .usdRub)

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
}
