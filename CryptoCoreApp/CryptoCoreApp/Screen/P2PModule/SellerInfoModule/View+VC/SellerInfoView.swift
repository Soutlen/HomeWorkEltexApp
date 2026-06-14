//
//  SellerInfoView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/11/26.
//

import UIKit
import Combine

final class SellerInfoView: UIView {
    
    private let selectOfferSubject = PassthroughSubject<P2POffer, Never>()
    private let exchangeSubject = PassthroughSubject<Void, Never>()
    
    var selectOfferPublisher: AnyPublisher<P2POffer, Never> {
        selectOfferSubject.eraseToAnyPublisher()
    }
    
    var exchangePublisher: AnyPublisher<Void, Never> {
        exchangeSubject.eraseToAnyPublisher()
    }
    
    private let avatarView = UIView()
    private let avatarLabel = UILabel()
    private let nameLabel = UILabel()
    private let ratingLabel = UILabel()
    private let dealsLabel = UILabel()
    private let daysLabel = UILabel()
    private let offersTitleLabel = UILabel()
    private let offersStack = UIStackView()
    private let exchangeButton = ActionButton()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func render(seller: SellerInfo, selectedOffer: P2POffer?) {
        let initial = seller.name.first.map { String($0).uppercased() } ?? "?"
        avatarLabel.text = initial
        nameLabel.text = seller.name
        ratingLabel.text = "★ \(String(format: "%.1f", seller.rating))"
        dealsLabel.text = "Сделок: \(seller.completedDeals)"
        daysLabel.text = "На платформе: \(seller.registeredDays) дн."
        
        offersStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for offer in seller.offers {
            let row = makeOfferRow(offer, selected: offer.id == selectedOffer?.id)
            offersStack.addArrangedSubview(row)
        }
        offersTitleLabel.isHidden = seller.offers.isEmpty
    }
    
    func setExchangeEnabled(_ enabled: Bool) {
        exchangeButton.isEnabled = enabled
        exchangeButton.alpha = enabled ? 1.0 : 0.5
    }
}

private extension SellerInfoView {
    func setupUI() {
        backgroundColor = Theme.colorDesignSystem.light
        
        avatarView.backgroundColor = Theme.colorDesignSystem.orange.withAlphaComponent(0.25)
        avatarView.layer.cornerRadius = 36
        avatarView.layer.masksToBounds = true
        avatarLabel.font = Theme.fontDesignSystem.bold(size: 28)
        avatarLabel.textAlignment = .center
        avatarView.addSubview(avatarLabel)
        
        nameLabel.font = Theme.fontDesignSystem.bold(size: 24)
        nameLabel.numberOfLines = 0
        
        let headerStack = UIStackView(arrangedSubviews: [avatarView, nameLabel])
        headerStack.axis = .horizontal
        headerStack.spacing = 16
        headerStack.alignment = .center
        
        ratingLabel.font = Theme.fontDesignSystem.medium(size: 18)
        dealsLabel.font = Theme.fontDesignSystem.regular(size: 16)
        daysLabel.font = Theme.fontDesignSystem.regular(size: 16)
        
        let topRow = UIStackView(arrangedSubviews: [ratingLabel, dealsLabel])
        topRow.axis = .horizontal
        topRow.spacing = 16
        topRow.distribution = .fillProportionally
        
        offersTitleLabel.text = "Активные офферы"
        offersTitleLabel.font = Theme.fontDesignSystem.bold(size: 18)
        
        offersStack.axis = .vertical
        offersStack.spacing = 8
        
        exchangeButton.setTitle("Совершить обмен", for: .normal)
        exchangeButton.addAction(UIAction { [weak self] _ in
            self?.exchangeSubject.send()
        }, for: .touchUpInside)
        
        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.addArrangedSubview(headerStack)
        contentStack.addArrangedSubview(topRow)
        contentStack.addArrangedSubview(daysLabel)
        contentStack.addArrangedSubview(offersTitleLabel)
        contentStack.addArrangedSubview(offersStack)
        contentStack.addArrangedSubview(exchangeButton)
        
        addSubview(scrollView)
        scrollView.addSubview(contentStack)
        
        avatarLabel.translatesAutoresizingMaskIntoConstraints = false
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            avatarView.widthAnchor.constraint(equalToConstant: 72),
            avatarView.heightAnchor.constraint(equalToConstant: 72),
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            
            exchangeButton.heightAnchor.constraint(equalToConstant: 52),
            
            scrollView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }
    
    func makeOfferRow(_ offer: P2POffer, selected: Bool) -> UIView {
        let button = UIButton(type: .system)
        let title = "\(offer.pair.send) → \(offer.pair.receive)   курс \(String(format: "%.4f", offer.rate))   резерв \(String(format: "%.0f", offer.reserve))"
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = Theme.fontDesignSystem.regular(size: 14)
        button.titleLabel?.numberOfLines = 0
        button.contentHorizontalAlignment = .leading
        button.setTitleColor(.label, for: .normal)
        button.backgroundColor = selected
            ? Theme.colorDesignSystem.orange.withAlphaComponent(0.30)
            : Theme.colorDesignSystem.orange.withAlphaComponent(0.10)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = selected ? 1.5 : 0
        button.layer.borderColor = Theme.colorDesignSystem.orange.cgColor
        button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
        button.addAction(UIAction { [weak self] _ in
            self?.selectOfferSubject.send(offer)
        }, for: .touchUpInside)
        
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 56).isActive = true
        return button
    }
}
