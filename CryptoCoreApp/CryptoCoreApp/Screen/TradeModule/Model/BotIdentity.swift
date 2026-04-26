//
//  BotIdentity.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import Foundation

struct BotPair {
    let base: String
    let counter: String
}

struct BotIdentity {
    let name: String
    let pair: BotPair
}
