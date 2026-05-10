//
//  WalletBalanceViewController.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/26/26.
//

import UIKit

final class WalletBalanceViewController: UIViewController {
    private let wallet: Wallet
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    private var balanceRows: [(code: CurrencyCode, value: Double)] = []
    private var creditRows: [(code: CurrencyCode, value: Double)] = []

    init(wallet: Wallet) {
        self.wallet = wallet
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Балансы"
        view.backgroundColor = .systemGroupedBackground

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        tableView.dataSource = self
        reloadData()
    }

    @objc
    private func closeTapped() {
        dismiss(animated: true)
    }

    private func reloadData() {
        let balances = wallet.getBalance()
        let credits = wallet.getCredit()
        
        balanceRows = balances
            .sorted { $0.key.rawValue < $1.key.rawValue}
            .map { (code: $0.key, value: $0.value) }
        
        creditRows = credits
            .sorted { $0.key.rawValue < $1.key.rawValue }
            .map { (code: $0.key, value: $0.value) }
        tableView.reloadData()
    }
}

extension WalletBalanceViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        2
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        section == 0 ? balanceRows.count : creditRows.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        section == 0 ? "Счета" : "Кредит (пополнения)"
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let id = "cell"
        let cell = tableView.dequeueReusableCell(withIdentifier: id)
            ?? UITableViewCell(style: .value1, reuseIdentifier: id)

        if indexPath.section == 0 {
            let row = balanceRows[indexPath.row]
            cell.textLabel?.text = row.code.rawValue
            cell.detailTextLabel?.text = String(format: "%.2f", row.value)
        } else {
            let row = creditRows[indexPath.row]
            cell.textLabel?.text = row.code.rawValue
            cell.detailTextLabel?.text = String(format: "%.2f", row.value)
        }

        return cell
    }
}
