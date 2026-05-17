//
//  LoadP2POffersUseCase.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

protocol LoadP2POffersUseCaseProtocol: AnyObject {
    func execute(
        pair: P2PPair,
        completion: @escaping (Result<P2POffersResult, P2PDataError>) -> Void
    )
}

final class LoadP2POffersUseCase: LoadP2POffersUseCaseProtocol {
    private let repository: P2PRepositoryProtocol
    
    init(repository: P2PRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(
        pair: P2PPair,
        completion: @escaping (Result<P2POffersResult, P2PDataError>) -> Void
    ) {
        repository.fetchOffers(for: pair, completion: completion)
    }
}
