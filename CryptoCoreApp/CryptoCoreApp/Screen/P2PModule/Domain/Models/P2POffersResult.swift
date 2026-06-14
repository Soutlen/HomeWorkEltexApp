//
//  P2POffersResult.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

struct P2POffersResult: Equatable {
    let offers: [P2POffer]
    let apiCurrencies: [CurrencyCode]
}
