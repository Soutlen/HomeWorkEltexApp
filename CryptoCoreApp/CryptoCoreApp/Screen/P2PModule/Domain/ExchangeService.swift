//
//  ExchangeService.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/4/26.
//

import Foundation

protocol ExchangeServiceProtocol: AnyObject {
    func exchange(
        amountSend: Double,
        offer: P2POffer,
        wallet: Wallet,
        completion: @escaping (Result<Void, ExchangeError>) -> Void
    )
}

final class ExchangeService: ExchangeServiceProtocol {
    func exchange(
        amountSend: Double,
        offer: P2POffer,
        wallet: Wallet,
        completion: @escaping (Result<Void, ExchangeError>) -> Void
    ) {
        guard amountSend > 0 else {
            completion(.failure(.invalidAmount))
            return
        }
        
        let send = offer.pair.send
        let receive = offer.pair.receive

        guard wallet.balance(of: send) >= amountSend else {
            completion(.failure(.insufficientBalance))
            return
        }
        
        do {
            try wallet.sell(
                base: send,
                counter: receive,
                price: offer.rate,
                amountBase: amountSend
            )
            completion(.success(()))
        } catch let error as ExchangeError {
            completion(.failure(error))
        } catch {
            completion(.failure(.failed))
        }
    }
}
