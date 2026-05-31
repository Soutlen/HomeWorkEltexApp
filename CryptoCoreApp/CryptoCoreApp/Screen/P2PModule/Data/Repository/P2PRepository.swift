//
//  P2PRepository.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

protocol P2PRepositoryProtocol: AnyObject {
    func fetchOffers(
        for pair: P2PPair,
        completion: @escaping (Result<P2POffersResult, P2PDataError>) -> Void
    )
    
    func balances(for pair: P2PPair) -> (send: Double, receive: Double)
    
    func exchange(
        amount: Double,
        offer: P2POffer,
        completion: @escaping (Result<Void, P2PDataError>) -> Void
    )
}

final class P2PRepository: P2PRepositoryProtocol {
    private let ratesGateway: RatesGatewayProtocol
    private let offerBuilder: OfferBuilderProtocol
    private let wallet: Wallet
    private let exchangeService: ExchangeServiceProtocol
    
    init(
        ratesGateway: RatesGatewayProtocol,
        offerBuilder: OfferBuilderProtocol,
        wallet: Wallet,
        exchangeService: ExchangeServiceProtocol
    ) {
        self.ratesGateway = ratesGateway
        self.offerBuilder = offerBuilder
        self.wallet = wallet
        self.exchangeService = exchangeService
    }
    
    func fetchOffers(
        for pair: P2PPair,
        completion: @escaping (Result<P2POffersResult, P2PDataError>) -> Void
    ) {
        AppLog.p2p.info("Fetch offers started. pair=\(pair.send.rawValue)/\(pair.receive.rawValue)")

        ratesGateway.fetchRates { result in
            switch result {
            case .failure(let error):
                AppLog.p2p.error("Fetch offers failed: network error", error: error)
                completion(.failure(.network(error)))

            case .success(let envelope):
                guard let rates = CoinbaseRatesMapper.map(envelope) else {
                    AppLog.p2p.error("Fetch offers failed: rates parsing failed. base=\(envelope.data.currency)")
                    completion(.failure(.parseFailed))
                    return
                }

                let currencies = rates.keys.sorted { $0.rawValue < $1.rawValue }
                let offers = self.offerBuilder.buildOffers(pair: pair, rates: rates)

                if offers.isEmpty {
                    AppLog.p2p.warning("Fetch offers failed: no offers. pair=\(pair.send.rawValue)/\(pair.receive.rawValue)")
                    completion(.failure(.noOffers))
                    return
                }

                AppLog.p2p.info("Fetch offers succeeded. offersCount=\(offers.count), currenciesCount=\(currencies.count)")
                completion(.success(P2POffersResult(offers: offers, apiCurrencies: currencies)))
            }
        }
    }
    
    func balances(for pair: P2PPair) -> (send: Double, receive: Double) {
        let result = (wallet.balance(of: pair.send), wallet.balance(of: pair.receive))

        AppLog.p2p.debug("Balances loaded. pair=\(pair.send.rawValue)/\(pair.receive.rawValue), send=\(result.0), receive=\(result.1)")

        return result
    }
    
    func exchange(
        amount: Double,
        offer: P2POffer,
        completion: @escaping (Result<Void, P2PDataError>) -> Void
    ) {
        AppLog.p2p.info("Exchange started. amount=\(amount), offerId=\(offer.id), pair=\(offer.pair.send.rawValue)/\(offer.pair.receive.rawValue)")

        exchangeService.exchange(amountSend: amount, offer: offer, wallet: wallet) { result in
            switch result {
            case .success:
                AppLog.p2p.info("Exchange succeeded. amount=\(amount), offerId=\(offer.id)")
                completion(.success(()))

            case .failure(let error):
                AppLog.p2p.error("Exchange failed. amount=\(amount), offerId=\(offer.id)", error: error)
                completion(.failure(.exchange(error)))
            }
        }
    }
}
