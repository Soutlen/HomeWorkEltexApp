//
//  P2PView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import UIKit
import Combine

final class P2PView: UIView {
    private let pickSendSubject = PassthroughSubject<Void, Never>()
    private let pickReceiveSubject = PassthroughSubject<Void, Never>()
    private let refreshSubject = PassthroughSubject<Void, Never>()
    private let offerTapSubject = PassthroughSubject<P2POffer, Never>()
    private let apiOnlySubject = PassthroughSubject<Bool, Never>()
    
    var pickSendPublisher: AnyPublisher<Void, Never> {
        pickSendSubject.eraseToAnyPublisher()
    }
    
    var pickReceivePublisher: AnyPublisher<Void, Never> {
        pickReceiveSubject.eraseToAnyPublisher()
    }
    
    var refreshPublisher: AnyPublisher<Void, Never> {
        refreshSubject.eraseToAnyPublisher()
    }
    
    var offerTapPublisher: AnyPublisher<P2POffer, Never> {
        offerTapSubject.eraseToAnyPublisher()
    }
    
    var apiOnlyPublisher: AnyPublisher<Bool, Never> {
        apiOnlySubject.eraseToAnyPublisher()
    }
    
    private let sendButton = UIButton(type: .system)
    private let separatorLabel = UILabel()
    private let receiveButton = UIButton(type: .system)
    private let pairRow = UIStackView()
    private let apiOnlySwitch = UISwitch()
    private let apiOnlyLabel = UILabel()
    private let refreshButton = UIButton(type: .system)
    private let balancesLabel = UILabel()
    private let stackView = UIStackView()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let loadingOverlay = UIView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private var offers: [P2POffer] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(state: P2PScreenState) {
        switch state {
        case .idle:
            setLoading(false)
        case .loading(let content):
            if let content { renderContent(content) }
            setLoading(true)
        case .loaded(let content):
            renderContent(content)
            setLoading(false)
        case .error(let content, _):
            if let content { renderContent(content) }
            setLoading(false)
        }
    }
    
    func setLoading(_ isLoading: Bool) {
        loadingOverlay.isHidden = !isLoading
        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
        tableView.isUserInteractionEnabled = !isLoading
        refreshButton.isEnabled = !isLoading
        sendButton.isEnabled = !isLoading
        receiveButton.isEnabled = !isLoading
    }
    
    func setApiOnly(_ on: Bool) {
        guard apiOnlySwitch.isOn != on else { return }
        apiOnlySwitch.setOn(on, animated: false)
    }
}

private extension P2PView {
    func setupUI() {
        backgroundColor = Theme.colorDesignSystem.light
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(P2POfferCell.self, forCellReuseIdentifier: P2POfferCell.reuseIdentifier)
        
        apiOnlyLabel.text = "Только валюты из API"
        apiOnlyLabel.font = Theme.fontDesignSystem.regular(size: 14)
        apiOnlySwitch.addTarget(self, action: #selector(apiOnlyChanged), for: .valueChanged)
        
        refreshButton.setTitle("Обновить предложения", for: .normal)
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)
        
        balancesLabel.numberOfLines = 0
        balancesLabel.font = Theme.fontDesignSystem.bold(size: 16)
        
        stylePairButton(sendButton)
        stylePairButton(receiveButton)
        sendButton.addTarget(self, action: #selector(pickSend), for: .touchUpInside)
        receiveButton.addTarget(self, action: #selector(pickReceive), for: .touchUpInside)
        
        separatorLabel.text = "→"
        separatorLabel.font = Theme.fontDesignSystem.medium(size: 18)
        separatorLabel.textAlignment = .center
        separatorLabel.setContentHuggingPriority(.required, for: .horizontal)
        
        pairRow.axis = .horizontal
        pairRow.spacing = 10
        pairRow.alignment = .center
        pairRow.distribution = .fill
        pairRow.addArrangedSubview(sendButton)
        pairRow.addArrangedSubview(separatorLabel)
        pairRow.addArrangedSubview(receiveButton)
        
        let apiRow = UIStackView(arrangedSubviews: [apiOnlyLabel, UIView(), apiOnlySwitch])
        apiRow.axis = .horizontal
        apiRow.alignment = .center
        
        stackView.axis = .vertical
        stackView.spacing = 10
        stackView.addArrangedSubview(pairRow)
        stackView.addArrangedSubview(apiRow)
        stackView.addArrangedSubview(refreshButton)
        stackView.addArrangedSubview(balancesLabel)
        stackView.addArrangedSubview(tableView)
        addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        loadingOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        loadingOverlay.layer.cornerRadius = 16
        loadingOverlay.layer.masksToBounds = true
        loadingOverlay.isHidden = true
        loadingOverlay.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.color = .white
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(loadingOverlay)
        loadingOverlay.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            sendButton.heightAnchor.constraint(equalToConstant: 48),
            receiveButton.heightAnchor.constraint(equalToConstant: 48),
            sendButton.widthAnchor.constraint(equalTo: receiveButton.widthAnchor),
            stackView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 12),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            loadingOverlay.widthAnchor.constraint(equalToConstant: 88),
            loadingOverlay.heightAnchor.constraint(equalToConstant: 88),
            loadingOverlay.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            loadingOverlay.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            loadingIndicator.centerXAnchor.constraint(equalTo: loadingOverlay.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: loadingOverlay.centerYAnchor)
        ])
    }
    
    func stylePairButton(_ button: UIButton) {
        button.titleLabel?.font = Theme.fontDesignSystem.medium(size: 18)
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = Theme.colorDesignSystem.orange.withAlphaComponent(0.18)
        button.layer.cornerRadius = Theme.sizeDesignSystem.CornerRadius.medium
        button.layer.masksToBounds = true
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
    }
    
    @objc func pickSend() { pickSendSubject.send() }
    @objc func pickReceive() { pickReceiveSubject.send() }
    @objc func refreshTapped() { refreshSubject.send() }
    @objc func apiOnlyChanged() { apiOnlySubject.send(apiOnlySwitch.isOn) }
    
    func renderContent(_ content: P2PContent) {
        sendButton.setTitle(content.pair.send.rawValue, for: .normal)
        receiveButton.setTitle(content.pair.receive.rawValue, for: .normal)
        offers = content.offers
        tableView.reloadData()
        balancesLabel.text =
        "Баланс: \(content.pair.send) = \(String(format: "%.2f", content.sendBalance)) | \(content.pair.receive) = \(String(format: "%.2f", content.receiveBalance))"
    }
}

extension P2PView: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        offers.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: P2POfferCell.reuseIdentifier,
            for: indexPath
        ) as? P2POfferCell else { return UITableViewCell() }
        cell.configure(offer: offers[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        offerTapSubject.send(offers[indexPath.row])
    }
}
