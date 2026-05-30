//
//  RatesGatewayTests.swift
//  CryptoCoreAppTests
//
//  Created by Евгений Глоба on 5/25/26.
//

import XCTest
@testable import CryptoCoreApp

final class RatesGatewayTests: XCTestCase {
    func testFetchRates_forwardsApiRequestResult() {
        let apiRequest = MockApiRequest()
        let expectedEnvelope = P2PTestFixtures.ratesEnvelope()

        apiRequest.result = Result<CoinbaseRatesEnvelope, NetworkError>.success(expectedEnvelope)

        let sut = RatesGateway(apiRequest: apiRequest)

        retainForTestLifetime(apiRequest)
        retainForTestLifetime(sut)

        let expectation = expectation(description: "fetch rates")
        
        sut.fetchRates { result in
            guard case .success(let envelope) = result else {
                return XCTFail("Expected success")
            }

            XCTAssertEqual(envelope.data.currency, "BTC")
            XCTAssertEqual(apiRequest.fetchCallCount, 1)

            expectation.fulfill()
        }

        waitForExpectations(timeout: 1)
    }
}
