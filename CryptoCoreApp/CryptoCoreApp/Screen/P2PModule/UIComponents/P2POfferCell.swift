//
//  P2POfferCell.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/3/26.
//

import UIKit

final class P2POfferCell: UITableViewCell {
    static let reuseIdentifier = "P2POfferCell"

    private let sellerLabel = UILabel()
    private let rateLabel = UILabel()
    private let reserveLabel = UILabel()
    private let stackView = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(offer: P2POffer) {
        sellerLabel.text = offer.sellerName
        rateLabel.text = "Курс: \(String(format: "%.6f", offer.rate)) \(offer.pair.receive)/\(offer.pair.send)"
        reserveLabel.text = "Резерв: \(String(format: "%.2f", offer.reserve)) \(offer.pair.receive)"
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        sellerLabel.text = nil
        rateLabel.text = nil
        reserveLabel.text = nil
    }
}

private extension P2POfferCell {
    func setupUI() {
        selectionStyle = .default

        sellerLabel.font = Theme.fontDesignSystem.bold(size: 16)
        sellerLabel.numberOfLines = 1

        rateLabel.font = Theme.fontDesignSystem.regular(size: 14)
        rateLabel.textColor = .secondaryLabel
        rateLabel.numberOfLines = 2

        reserveLabel.font = Theme.fontDesignSystem.regular(size: 13)
        reserveLabel.textColor = .tertiaryLabel
        reserveLabel.numberOfLines = 1

        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.translatesAutoresizingMaskIntoConstraints = false

        stackView.addArrangedSubview(sellerLabel)
        stackView.addArrangedSubview(rateLabel)
        stackView.addArrangedSubview(reserveLabel)

        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }
}
