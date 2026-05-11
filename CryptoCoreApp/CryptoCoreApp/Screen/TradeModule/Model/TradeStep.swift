//
//  TradeStep.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import Foundation

enum TradeAction {
    case buy
    case sell
    case hold
}

struct TradeStep {
    let step: Int
    let action: TradeAction
    let price: Double
    let description: String
    let incomeDelta: Double?
    
    init(
        step: Int,
        action: TradeAction,
        price: Double,
        description: String,
        incomeDelta: Double? = nil
    ) {
        self.step = step
        self.action = action
        self.price = price
        self.description = description
        self.incomeDelta = incomeDelta
    }
}

struct BotDayResult {
    let dayIndex: Int
    let botName: String
    let pair: BotPair
    let baseStart: Double
    let baseEnd: Double
    let counterStart: Double
    let counterEnd: Double
    
    var counterDelta: Double { counterEnd - counterStart }
    var baseDelta: Double { baseEnd - baseStart }
}
