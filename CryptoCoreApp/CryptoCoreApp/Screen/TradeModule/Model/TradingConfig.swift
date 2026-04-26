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
    
    static let standard = TradingConfig(
        minOperationDay: 5,
        maxOperationDay: 15,
        days: 3
    )
}


