//
//  TradingConfig.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import Foundation

struct TradingConfig {
    let minOperationDay: Int
    let maxOperationDay: Int
    let days: Int
    let buyDiscount: Double
    let sellPremium: Double
    let fractionRange: ClosedRange<Double>
    let driftRange: ClosedRange<Double>
    let priceFloorFactor: Double
    let feeRate: Double

    static let standard = TradingConfig(
        minOperationDay: 5,
        maxOperationDay: 15,
        days: 3,
        buyDiscount: 0.02,
        sellPremium: 0.02,
        fractionRange: 0.01...0.05,
        driftRange: -0.008...0.008,
        priceFloorFactor: 0.2,
        feeRate: 0.0015
    )
}


