//
//  SellerInfoViewModel.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import Foundation
import Combine

final class SellerInfoViewModel {
    
    let seller: SellerInfo
    
    @Published private(set) var selectedOffer: P2POffer?
    
    var isExchangeEnabledPublisher: AnyPublisher<Bool, Never> {
        $selectedOffer
            .map { $0 != nil }
            .eraseToAnyPublisher()
    }
    
    private let onExchange: (P2POffer) -> Void
    
    init(seller: SellerInfo, onExchange: @escaping (P2POffer) -> Void) {
        self.seller = seller
        self.onExchange = onExchange
        self.selectedOffer = seller.offers.first
    }
    
    func selectOffer(_ offer: P2POffer) {
        selectedOffer = offer
    }
    
    func exchangeTapped() {
        guard let offer = selectedOffer else { return }
        onExchange(offer)
    }
}
