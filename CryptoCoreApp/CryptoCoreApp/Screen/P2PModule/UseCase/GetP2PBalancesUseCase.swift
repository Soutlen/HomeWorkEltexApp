//
//  GetP2PBalancesUseCase.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/17/26.
//

import Foundation

protocol GetP2PBalancesUseCaseProtocol: AnyObject {
    func execute(pair: P2PPair) -> (send: Double, receive: Double)
}

final class GetP2PBalancesUseCase: GetP2PBalancesUseCaseProtocol {
    private let repository: P2PRepositoryProtocol
    
    init(repository: P2PRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(pair: P2PPair) -> (send: Double, receive: Double) {
        repository.balances(for: pair)
    }
}
