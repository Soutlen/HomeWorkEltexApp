//
//  ExchangeP2POfferUseCase.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

protocol ExchangeP2POfferUseCaseProtocol: AnyObject {
    func execute(
        amount: Double,
        offer: P2POffer,
        completion: @escaping (Result<Void, P2PDataError>) -> Void
    )
}

final class ExchangeP2POfferUseCase: ExchangeP2POfferUseCaseProtocol {
    private let repository: P2PRepositoryProtocol
    
    init(repository: P2PRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(
        amount: Double,
        offer: P2POffer,
        completion: @escaping (Result<Void, P2PDataError>) -> Void
    ) {
        repository.exchange(amount: amount, offer: offer, completion: completion)
    }
}
