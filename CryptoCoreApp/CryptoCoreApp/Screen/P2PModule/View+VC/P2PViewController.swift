//
//  P2PViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import UIKit
import Combine

final class P2PViewController: UIViewController {

    private let contentView = P2PView()
    private let viewModel: P2PViewModel
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: P2PViewModel) {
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
        title = "P2P"

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "wallet.pass"),
            style: .plain,
            target: self,
            action: #selector(walletButtonTapped)
        )

        bindInputs()
        bindOutputs()
        viewModel.onAppear()
    }
    
    @objc private func walletButtonTapped() {
        viewModel.walletTapped()
    }
}

private extension P2PViewController {
    func bindInputs() {
        contentView.pickSendPublisher
            .sink { [weak self] in self?.viewModel.pickSendTapped() }
            .store(in: &cancellables)
        
        contentView.pickReceivePublisher
            .sink { [weak self] in self?.viewModel.pickReceiveTapped() }
            .store(in: &cancellables)
        
        contentView.refreshPublisher
            .sink { [weak self] in self?.viewModel.refresh() }
            .store(in: &cancellables)
        
        contentView.apiOnlyPublisher
            .sink { [weak self] isOn in self?.viewModel.setApiOnly(isOn) }
            .store(in: &cancellables)
        
        contentView.offerTapPublisher
            .sink { [weak self] offer in self?.viewModel.offerTapped(offer) }
            .store(in: &cancellables)
    }
    
    func bindOutputs() {
        viewModel.$content
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] content in
                self?.contentView.render(content)
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.contentView.setLoading(isLoading)
            }
            .store(in: &cancellables)
        
        viewModel.$apiOnly
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] apiOnly in
                self?.contentView.setApiOnly(apiOnly)
            }
            .store(in: &cancellables)
        
        viewModel.errorPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.showAlert(title: "Ошибка", message: message)
            }
            .store(in: &cancellables)
        
        viewModel.successPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                self?.showAlert(title: "Готово", message: message)
            }
            .store(in: &cancellables)
    }
    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
