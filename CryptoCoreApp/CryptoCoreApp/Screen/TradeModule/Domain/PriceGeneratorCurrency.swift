//
//  PriceGeneratorCurrency.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

final class PriceGeneratorCurrency {
    
    let startPrice: Double
    private var lastPrice: Double
    
    init(startPrice: Double)  {
        self.startPrice = startPrice
        self.lastPrice = startPrice
    }
    
    func nextPrice() -> Double {
        let floating = lastPrice * Double.random(in: -0.008...0.008)
        lastPrice = max(lastPrice + floating, startPrice * 0.2)
        return lastPrice
    }
}

