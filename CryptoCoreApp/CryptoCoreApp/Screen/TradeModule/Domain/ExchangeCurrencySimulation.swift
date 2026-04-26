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

        if isBuying {
            let counterBalance = wallet.balance(currency: pair.counter)
            let spend = counterBalance * group
            guard spend > 0 else { return false }

            return wallet.buy(
                base: pair.base,
                counter: pair.counter,
                price: price,
                amountCounter: spend
            )
        } else {
            let baseBalance = wallet.balance(currency: pair.base)
            let sellAmount = baseBalance * group
            guard sellAmount > 0 else { return false }

            return wallet.sell(
                base: pair.base,
                counter: pair.counter,
                price: price,
                amountBase: sellAmount
            )
        }
    }

    func baseBalanceSnapshot() -> Double {
        wallet.balance(currency: pair.base)
    }

    func counterBalanceSnapshot() -> Double {
        wallet.balance(currency: pair.counter)
    }
}
