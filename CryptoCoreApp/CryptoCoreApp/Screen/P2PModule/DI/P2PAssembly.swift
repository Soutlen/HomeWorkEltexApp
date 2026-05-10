//
//  P2PAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/3/26.
//

import UIKit

enum P2PAssembly {
    static func makeP2PScreen() -> UIViewController {
        let apiRequest: ApiRequestProtocol = ApiRequest()
        let offerBuilder: OfferBuilderProtocol = OfferBuilder()
        let exchangeService: ExchangeServiceProtocol = ExchangeService()

        let presenter = P2PPresenter(
            wallet: AppServices.wallet,
            apiRequest: apiRequest,
            offerBuilder: offerBuilder,
            exchangeService: exchangeService
        )

        return P2PViewController(presenter: presenter)
    }
}
