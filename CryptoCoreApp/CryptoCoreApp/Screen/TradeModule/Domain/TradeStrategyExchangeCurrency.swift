//
//  TradeStrategyExchangeCurrency.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

final class TradeStrategyExchangeCurrency {
    private let buyDiscount: Double
    private let sellPremium: Double
    
    init(buyDiscount: Double = 0.02, sellPremium: Double = 0.02) {
        self.buyDiscount = buyDiscount
        self.sellPremium = sellPremium
    }
    
    func chooseAction(
        price: Double,
        baseBalance: Double,
        counterBalance: Double,
        buyPrice: Double?,
        priceAnchor: Double
    ) -> TradeAction {
        if baseBalance > 0 {
            let reference = buyPrice ?? priceAnchor
            return price >= reference * (1 + sellPremium) ? .sell : .hold
        }
        if counterBalance > 0, price <= priceAnchor * (1 - buyDiscount) {
            return .buy
        }
        return .hold
    }
}

