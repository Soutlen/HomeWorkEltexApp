//
//  FeedbackDirectionSelectorView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 5/31/26.
//

import UIKit

protocol FeedbackDirectionSelectorViewDelegate: AnyObject {
    func directionSelectorView(
        _ view: FeedbackDirectionSelectorView,
        didChangeSelectedDirections direction: Set<String>
    )
}

final class FeedbackDirectionSelectorView: UIView {
    weak var delegate: FeedbackDirectionSelectorViewDelegate?
    
    private let titleLabel = UILabel()
    private let stackView = UIStackView()
    
    private var directions: [String] = []
    private var selectedDirections: Set<String> = []
    private var buttons: [UIButton] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(directions: [String], selectedDirections: Set<String>) {
        self.directions = directions
        self.selectedDirections = selectedDirections
        reloadButtons()
    }
}

private extension FeedbackDirectionSelectorView {
    func setupUI() {
        setupLabel()
        setupStakckView()
    }
    
    func setupLabel() {
        titleLabel.text = "Направление обращения"
        titleLabel.font = .systemFont(ofSize: 17, weight: .semibold)
        titleLabel.textColor = .label
    }
    
    func setupStakckView() {
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .fill
        
        let containerStack = UIStackView(arrangedSubviews: [titleLabel, stackView])
        containerStack.axis = .vertical
        containerStack.spacing = 10
        
        addSubview(containerStack)
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: topAnchor),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    func reloadButtons() {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        buttons.removeAll()
        
        directions.forEach { direction in
            let button = makeButton(title: direction)
            buttons.append(button)
            stackView.addArrangedSubview(button)
        }
    }
    
    func makeButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.contentHorizontalAlignment = .leading
        button.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 14, bottom: 10, right: 14)
        
        button.addAction(UIAction { [weak self, weak button] _ in
            guard let self, let button else { return }
            self.toggleDirection(title)
            self.updateButtonAppearance(button, isSelected: self.selectedDirections.contains(title))
            self.delegate?.directionSelectorView(self, didChangeSelectedDirections: self.selectedDirections)
        }, for: .touchUpInside)
        return button
    }
    
    func toggleDirection(_ direction: String) {
        if selectedDirections.contains(direction) {
            selectedDirections.remove(direction)
        } else {
            selectedDirections.insert(direction)
        }
    }
    
    func updateButtonAppearance(_ button: UIButton, isSelected: Bool) {
        button.backgroundColor = isSelected ? UIColor.systemBlue.withAlphaComponent(0.15) : UIColor.systemGray6
        button.layer.borderColor = isSelected ? UIColor.systemBlue.cgColor : UIColor.systemGray4.cgColor
        button.setTitleColor(isSelected ? .systemBlue : .label, for: .normal)
    }
}
