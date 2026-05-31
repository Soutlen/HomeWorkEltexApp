//
//  Wallet.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import Foundation

final class Wallet {
    private var balances: [CurrencyCode: Double]
    private var credit: [CurrencyCode: Double] = [:]
    private let queue = DispatchQueue(label: "com.crypto.wallet.serial")
    private let feeRate: Double

    init(initialBalances: [CurrencyCode: Double], feeRate: Double = 0.0015) {
        self.balances = initialBalances
        self.feeRate = feeRate
    }

    func balance(of currency: CurrencyCode) -> Double {
        queue.sync { balances[currency] ?? 0 }
    }

    func getBalance() -> [CurrencyCode: Double] {
        queue.sync { balances }
    }

    func getCredit() -> [CurrencyCode: Double] {
        queue.sync { credit }
    }

    func buy(
        base: CurrencyCode,
        counter: CurrencyCode,
        price: Double,
        amountCounter: Double
    ) throws {
        try queue.sync {
            guard price > 0 else { throw ExchangeError.invalidPrice }
            guard amountCounter > 0 else { throw ExchangeError.invalidAmount }
            
            let counterBalance = balances[counter] ?? 0
            guard counterBalance >= amountCounter else {
                throw ExchangeError.insufficientBalance
            }
            
            balances[counter] = counterBalance - amountCounter
            let baseWithoutFee = amountCounter / price
            let baseWithFee = baseWithoutFee * (1 - feeRate)
            balances[base] = (balances[base] ?? 0) + baseWithFee
        }
    }

    func sell(
        base: CurrencyCode,
        counter: CurrencyCode,
        price: Double,
        amountBase: Double
    ) throws {
        try queue.sync {
            guard price > 0 else { throw ExchangeError.invalidPrice }
            guard amountBase > 0 else { throw ExchangeError.invalidAmount }
            let baseBalance = balances[base] ?? 0
            guard baseBalance >= amountBase else {
                throw ExchangeError.insufficientBalance
            }
            balances[base] = baseBalance - amountBase
            let counterWithoutFee = amountBase * price
            let counterWithFee = counterWithoutFee * (1 - feeRate)
            balances[counter] = (balances[counter] ?? 0) + counterWithFee
        }
    }
}
