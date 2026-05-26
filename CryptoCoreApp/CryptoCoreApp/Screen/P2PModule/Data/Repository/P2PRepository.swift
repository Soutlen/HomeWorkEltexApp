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
        ratesGateway.fetchRates { result in
            switch result {
            case .failure(let error):
                completion(.failure(.network(error)))
            case .success(let envelope):
                guard let rates = CoinbaseRatesMapper.map(envelope) else {
                    completion(.failure(.parseFailed))
                    return
                }
                
                let currencies = rates.keys.sorted { $0.rawValue < $1.rawValue }
                let offers = self.offerBuilder.buildOffers(pair: pair, rates: rates)
                if offers.isEmpty {
                    completion(.failure(.noOffers))
                    return
                }
                completion(.success(P2POffersResult(offers: offers, apiCurrencies: currencies)))
            }
        }
    }
    
    func balances(for pair: P2PPair) -> (send: Double, receive: Double) {
        (wallet.balance(of: pair.send), wallet.balance(of: pair.receive))
    }
    
    func exchange(
        amount: Double,
        offer: P2POffer,
        completion: @escaping (Result<Void, P2PDataError>) -> Void
    ) {
        exchangeService.exchange(amountSend: amount, offer: offer, wallet: wallet) { result in
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                completion(.failure(.exchange(error)))
            }
        }
    }
}
