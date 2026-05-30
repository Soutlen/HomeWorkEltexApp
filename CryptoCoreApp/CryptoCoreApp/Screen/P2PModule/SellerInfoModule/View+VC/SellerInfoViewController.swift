//
//  SellerInfoViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit
import Combine

final class SellerInfoViewController: UIViewController {
    
    private let contentView = SellerInfoView()
    private let viewModel: SellerInfoViewModel
    private var cancellables = Set<AnyCancellable>()
    
    init(viewModel: SellerInfoViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func loadView() {
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Продавец"
        bindInputs()
        bindOutputs()
    }
}

private extension SellerInfoViewController {
    func bindInputs() {
        contentView.selectOfferPublisher
            .sink { [weak self] offer in
                self?.viewModel.selectOffer(offer)
            }
            .store(in: &cancellables)
        
        contentView.exchangePublisher
            .sink { [weak self] in
                self?.viewModel.exchangeTapped()
            }
            .store(in: &cancellables)
    }
    
    func bindOutputs() {
        viewModel.$selectedOffer
            .receive(on: DispatchQueue.main)
            .sink { [weak self] selected in
                guard let self else { return }
                self.contentView.render(seller: self.viewModel.seller, selectedOffer: selected)
            }
            .store(in: &cancellables)
        
        viewModel.isExchangeEnabledPublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] enabled in
                self?.contentView.setExchangeEnabled(enabled)
            }
            .store(in: &cancellables)
    }
}
