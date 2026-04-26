//
//  TradeStrategyExchangeCurrency.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

final class TradeStrategyExchangeCurrency {
    func chooseAction(
        price: Double,
        baseBalance: Double,
        counterBalance: Double,
        buyPrice: Double?,
        priceAnchor: Double
    ) -> TradeAction {
        if baseBalance > 0 {
            let reference = buyPrice ?? priceAnchor
            return price >= reference * 1.02 ? .sell : .hold
        }
        if counterBalance > 0, price <= priceAnchor * 0.98 {
            return .buy
        }
        return .hold
    }
}

