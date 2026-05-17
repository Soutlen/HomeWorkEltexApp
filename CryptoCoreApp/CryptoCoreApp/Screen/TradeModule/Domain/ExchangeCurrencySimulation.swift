//
//  ExchangeCurrencySimulation.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

final class ExchangeCurrencySimulation {
    private let wallet: Wallet
    private let pair: BotPair

    init(wallet: Wallet, pair: BotPair) {
        self.wallet = wallet
        self.pair = pair
    }

    func trade(isBuying: Bool, price: Double, group: Double) -> Bool {
        guard price > 0, group > 0 else { return false }
        
        do {
            if isBuying {
                let spend = wallet.balance(of: pair.counter) * group
                guard spend > 0 else { return false }
                try wallet.buy(base: pair.base, counter: pair.counter, price: price, amountCounter: spend)
            } else {
                let sellAmount = wallet.balance(of: pair.base) * group
                guard sellAmount > 0 else { return false }
                try wallet.sell(base: pair.base, counter: pair.counter, price: price, amountBase: sellAmount)
            }
            return true
        } catch {
            return false
        }
    }

    func baseBalanceSnapshot() -> Double { wallet.balance(of: pair.base) }
    func counterBalanceSnapshot() -> Double { wallet.balance(of: pair.counter) }
}
