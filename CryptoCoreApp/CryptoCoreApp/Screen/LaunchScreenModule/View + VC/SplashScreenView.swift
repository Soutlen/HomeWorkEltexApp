//
//  LaunchScreenView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/21/26.
//

import UIKit
import QuartzCore

final class SplashScreenView: UIView {

    private let titleLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: .zero)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func startIconAnimations() {
        titleLabel.layer.removeAnimation(forKey: "rotation")
        titleLabel.layer.removeAnimation(forKey: "pulse")

        let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.fromValue = 0
        rotation.toValue = CGFloat.pi * 2
        rotation.duration = 2
        rotation.repeatCount = .greatestFiniteMagnitude
        titleLabel.layer.add(rotation, forKey: "rotation")

        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 1
        pulse.toValue = 0.5
        pulse.duration = 0.8
        pulse.autoreverses = true
        pulse.repeatCount = .greatestFiniteMagnitude
        titleLabel.layer.add(pulse, forKey: "pulse")
    }
}

private extension SplashScreenView {
    func setupUI() {
        backgroundColor = Theme.colorDesignSystem.light
        addSubviews()
        setupLabels()
        setupConstraints()
    }

    func addSubviews() {
        addSubview(titleLabel)
    }

    func setupLabels() {
        titleLabel.text = "CryptoCoreApp"
        titleLabel.textAlignment = .center
        titleLabel.textColor = Theme.colorDesignSystem.black
        titleLabel.font = Theme.fontDesignSystem.bold(size: 36)
        titleLabel.numberOfLines = 1
    }

    func setupConstraints() {
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            titleLabel.heightAnchor.constraint(equalToConstant: 80)
        ])
    }
}
