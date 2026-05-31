//
//  SellerInfo.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation

struct SellerInfo: Equatable {
    let name: String
    let rating: Double
    let completedDeals: Int
    let registeredDays: Int
    let offers: [P2POffer]
}

enum SellerInfoMockGenerator {
    static func make(from offer: P2POffer, allOffers: [P2POffer]) -> SellerInfo {
        let sellerName = offer.sellerName
        let seed = abs(sellerName.hashValue)
        
        let rating = 3.5 + Double(seed % 16) / 10.0
        let completedDeals = 50 + (seed % 1500)
        let registeredDays = 60 + (seed % 720)
        
        let sellerOffers = allOffers.filter { $0.sellerName == sellerName }
        
        return SellerInfo(
            name: sellerName,
            rating: (rating * 10).rounded() / 10,
            completedDeals: completedDeals,
            registeredDays: registeredDays,
            offers: sellerOffers
        )
    }
}
