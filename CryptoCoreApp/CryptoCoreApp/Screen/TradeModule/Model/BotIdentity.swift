//
//  BotIdentity.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import Foundation

struct BotPair: Hashable {
    let base: CurrencyCode
    let counter: CurrencyCode
}

struct BotIdentity {
    let name: String
    let pair: BotPair
}
