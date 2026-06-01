//
//  SellerInfoAssembly.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit

enum SellerInfoAssembly {
    static func make(
        seller: SellerInfo,
        onExchange: @escaping (P2POffer) -> Void
    ) -> UIViewController {
        let viewModel = SellerInfoViewModel(seller: seller, onExchange: onExchange)
        return SellerInfoViewController(viewModel: viewModel)
    }
}
