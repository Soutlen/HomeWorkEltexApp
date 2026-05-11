//
//  AppServices.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/3/26.
//

import Foundation
enum AppServices {
    static let wallet: Wallet = Wallet(
        initialBalances: [
            .usd: 10000,
            .rub: 15000,
            .btc: 0.25,
            .eth: 0.25
        ],
        feeRate: TradingConfig.standard.feeRate
    )
    
    static let authStore: AuthStoreProtocol = KeychainAuthStore()
    static let authService: AuthServiceProtocol = AuthService(store: authStore)
}
