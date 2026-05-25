//
//  CurrencyPairCollectionViewCell.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/13/26.
//

import UIKit

protocol CurrencyPairCollectionViewCellDelegate: AnyObject {
    func currencyCollectionViewCell(
        _ cell: CurrencyPairCollectionViewCell,
        didSelectFavorite currency: CurrencyModel
    )
}

final class CurrencyPairCollectionViewCell: UICollectionViewCell {
    static let reuseIdentifier: String = "CurrencyPairCollectionViewCell"

    private let currencyLabel = UILabel()
    private let favoriteButton = UIButton()
    
    private let defaultBackgroundColor = Theme.colorDesignSystem.orange
    private let selectedBackgroundColor = UIColor.systemGreen.withAlphaComponent(0.85)
    
    private var currency: CurrencyModel?
    
    weak var delegate: CurrencyPairCollectionViewCellDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        contentView.transform = .identity
        contentView.backgroundColor = defaultBackgroundColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(currency: CurrencyModel) {
        self.currency = currency
        currencyLabel.text = currency.currency.rawValue
        updateFavoriteAppearance()
    }
    
    func animateSelectionFeedback(completion: (() -> Void)? = nil) {
        UIView.animate(
            withDuration: 0.12,
            animations: { [weak self] in
                self?.contentView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
                self?.contentView.backgroundColor = self?.selectedBackgroundColor
            },
            completion: { [weak self] _ in
            UIView.animate(
                withDuration: 0.28,
                delay: 0,
                usingSpringWithDamping: 0.68,
                initialSpringVelocity: 0.8,
                options: [.curveEaseOut],
                animations: {
                    self?.contentView.transform = .identity
                },
                completion: { _ in
                    completion?()
                }
            )
        })
    }
}

//MARK: - UI
private extension CurrencyPairCollectionViewCell {
    func setupUI() {
        contentView.backgroundColor = defaultBackgroundColor
        layer.cornerRadius = Theme.sizeDesignSystem.CornerRadius.medium
        contentView.backgroundColor = Theme.colorDesignSystem.orange
        contentView.layer.cornerRadius = Theme.sizeDesignSystem.CornerRadius.medium
        contentView.layer.masksToBounds = true
        
        addSubviews()
        setupLabel()
        setupButton()
        setupConstraints()
    }
    
    func addSubviews() {
        contentView.addSubview(currencyLabel)
        contentView.addSubview(favoriteButton)
    }
    
    func setupLabel() {
        currencyLabel.textColor = Theme.colorDesignSystem.black
        currencyLabel.textAlignment = .center
        currencyLabel.font = Theme.fontDesignSystem.regular(size: 24)
        currencyLabel.numberOfLines = 1
    }
    
    func setupButton() {
        favoriteButton.addTarget(
            self,
            action: #selector(favoriteTapped),
            for: .touchUpInside
        )
    }
    
    func updateFavoriteAppearance() {
        guard let currency = currency else { return }
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        let image = currency.isFavorite
        ? UIImage(systemName: "star.fill", withConfiguration: config)?.withTintColor(.yellow)
        : UIImage(systemName: "star", withConfiguration: config)?.withTintColor(.systemGray4)
        
        favoriteButton.setImage(image, for: .normal)
    }
    
    func setupConstraints() {
        currencyLabel.translatesAutoresizingMaskIntoConstraints = false
        favoriteButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            currencyLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            currencyLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentView.trailingAnchor.constraint(equalTo: currencyLabel.trailingAnchor, constant: 16),
            
            favoriteButton.topAnchor.constraint(equalTo: currencyLabel.topAnchor, constant: -4),
            favoriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            favoriteButton.heightAnchor.constraint(equalToConstant: 24),
            favoriteButton.widthAnchor.constraint(equalToConstant: 24),
        ])
    }
    
    @objc
    func favoriteTapped() {
        guard let currency = currency else { return }
        delegate?.currencyCollectionViewCell(self, didSelectFavorite: currency)
    }
}


