//
//  PriceGeneratorCurrency.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

final class PriceGeneratorCurrency {
    private let driftRange: ClosedRange<Double>
    private let floorFactor: Double
    let startPrice: Double
    private var lastPrice: Double
    
    init(
        startPrice: Double,
        driftRange: ClosedRange<Double> = -0.008...0.008,
        floorFactor: Double = 0.2
    ) {
        self.startPrice = startPrice
        self.lastPrice = startPrice
        self.driftRange = driftRange
        self.floorFactor = floorFactor
    }

    
    func nextPrice() -> Double {
        let floating = lastPrice * Double.random(in: driftRange)
        lastPrice = max(lastPrice + floating, startPrice * floorFactor)
        return lastPrice
    }
}

