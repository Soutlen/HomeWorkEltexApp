//
//  Wallet.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import Foundation

final class Wallet {
    private var balances: [String: Double]
    private var credit: [String: Double] = [:]
    private let queue = DispatchQueue(label: "com.crypto.wallet.serial")
    private let feeRate = 0.0015

    init(initialBalances: [String: Double]) {
        self.balances = initialBalances
    }

    func balance(currency: String) -> Double {
        queue.sync { balances[currency] ?? 0 }
    }

    func getBalance() -> [String: Double] {
        queue.sync { balances }
    }

    func getCredit() -> [String: Double] {
        queue.sync { credit }
    }

    func buy(base: String, counter: String, price: Double, amountCounter: Double) -> Bool {
        queue.sync {
            guard price > 0, amountCounter > 0 else { return false }

            let counterBalance = balances[counter] ?? 0
            guard counterBalance >= amountCounter else { return false }

            balances[counter] = counterBalance - amountCounter

            let baseWithoutFee = amountCounter / price
            let baseWithFee = baseWithoutFee * (1 - feeRate)
            balances[base] = (balances[base] ?? 0) + baseWithFee

            return true
        }
    }

    func sell(base: String, counter: String, price: Double, amountBase: Double) -> Bool {
        queue.sync {
            guard price > 0, amountBase > 0 else { return false }

            let baseBalance = balances[base] ?? 0
            guard baseBalance >= amountBase else { return false }

            balances[base] = baseBalance - amountBase

            let counterWithoutFee = amountBase * price
            let counterWithFee = counterWithoutFee * (1 - feeRate)
            balances[counter] = (balances[counter] ?? 0) + counterWithFee

            return true
        }
    }
}
