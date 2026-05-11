//
//  P2PAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/3/26.
//

import UIKit

enum P2PAssembly {
    static func makeP2PTab() -> (UINavigationController, P2PCoordinator) {
        let navigationController = UINavigationController()
        
        let dependencies = P2PDependencies(
            wallet: AppServices.wallet,
            apiRequest: ApiRequest(),
            offerBuilder: OfferBuilder(),
            exchangeService: ExchangeService()
        )
        
        let coordinator = P2PCoordinator(
            navigationController: navigationController,
            dependencies: dependencies
        )
        coordinator.start()
        
        return (navigationController, coordinator)
    }
}
