//
//  OfferBuilder.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/4/26.
//

import Foundation

protocol OfferBuilderProtocol: AnyObject {
    func buildOffers(pair: P2PPair, rates: [CurrencyCode: Double]) -> [P2POffer]
}

struct OfferBuilderPolicy {
    let discountRange: ClosedRange<Double>
    let reserveRange: ClosedRange<Double>
    
    static let `default` = OfferBuilderPolicy(
        discountRange: 0.001...0.02,
        reserveRange: 500...30_000
    )
}

final class OfferBuilder: OfferBuilderProtocol {
    private let sellers: [String]
    private let policy: OfferBuilderPolicy

    init(
        sellers: [String] = [
            "BotBtcMaster","BotSuperBitcoin","BotBTCUSD","BotCryptoGenius",
            "BotBTCMaestro","BotRUBETH","BotFiatToEth","BotEthMaster"
        ],
        policy: OfferBuilderPolicy = .default
    ) {
        self.sellers = sellers
        self.policy = policy
    }

    func buildOffers(pair: P2PPair, rates: [CurrencyCode: Double]) -> [P2POffer] {
        guard
            let rSend = rates[pair.send],
            let rRecv = rates[pair.receive],
            rSend > 0, rRecv > 0
        else { return [] }
        
        let marketRate = rRecv / rSend
        guard marketRate > 0 else { return [] }

        return sellers.map { seller in
            let discount = Double.random(in: policy.discountRange)
            let id = "\(seller)|\(pair.send.rawValue)|\(pair.receive.rawValue)"
            return P2POffer(
                id: id,
                sellerName: seller,
                pair: pair,
                rate: marketRate * (1 - discount),
                reserve: Double.random(in: policy.reserveRange)
            )
        }.sorted { $0.rate > $1.rate }
    }
}
