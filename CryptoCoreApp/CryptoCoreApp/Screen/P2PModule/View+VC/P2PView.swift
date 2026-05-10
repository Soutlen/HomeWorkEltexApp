//
//  P2PView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import UIKit

final class P2PView: UIView {

    var onPickSend: (() -> Void)?
    var onPickReceive: (() -> Void)?
    var onRefresh: (() -> Void)?
    var onOfferTap: ((P2POffer) -> Void)?
    var onApiOnlyChanged: ((Bool) -> Void)?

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

    func renderPair(_ pair: P2PPair) {
        sendButton.setTitle(pair.send.rawValue, for: .normal)
        receiveButton.setTitle(pair.receive.rawValue, for: .normal)
    }

    func render(
        pair: P2PPair,
        sendBalance: Double,
        receiveBalance: Double,
        offers: [P2POffer]
    ) {
        renderPair(pair)

        self.offers = offers
        tableView.reloadData()

        balancesLabel.text =
        "Баланс: \(pair.send) = \(String(format: "%.2f", sendBalance)) | \(pair.receive) = \(String(format: "%.2f", receiveBalance))"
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

    @objc func pickSend() { onPickSend?() }
    @objc func pickReceive() { onPickReceive?() }
    @objc func refreshTapped() { onRefresh?() }

    @objc func apiOnlyChanged() {
        onApiOnlyChanged?(apiOnlySwitch.isOn)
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
        onOfferTap?(offers[indexPath.row])
    }
}
