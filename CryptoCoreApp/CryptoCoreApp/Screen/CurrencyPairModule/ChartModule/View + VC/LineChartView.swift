//
//  LineChartView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/19/26.
//

import UIKit

final class LineChartView: UIView {
    
    private let lineChart = CAShapeLayer()
    private let currentPriceLayer = CAShapeLayer()
    private let pulseLayer = CAShapeLayer()
    
    private var prices: [Double] = []
    
    private let radius: CGFloat = 4
    private let pulseRadius: CGFloat = 10
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        setupLineChart()
    }
    
    func setPrices(_ value: [Double]) {
        prices = value
        setNeedsLayout()
    }
}

private extension LineChartView {
    func setupUI() {
        addSubviews()
        setupLayerIndicator()
    }
    
    func addSubviews() {
        layer.addSublayer(lineChart)
        layer.addSublayer(currentPriceLayer)
        layer.addSublayer(pulseLayer)
    }
    
    func setupLayerIndicator() {
        lineChart.fillColor = UIColor.clear.cgColor
        lineChart.strokeColor = UIColor.blue.cgColor
        lineChart.lineWidth = 2
        lineChart.lineJoin = .round
        lineChart.frame = bounds
        
        pulseLayer.fillColor = UIColor.systemBlue.withAlphaComponent(0.25).cgColor
        pulseLayer.strokeColor = UIColor.clear.cgColor
        pulseLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        
        currentPriceLayer.fillColor = UIColor.systemBlue.cgColor
        currentPriceLayer.strokeColor = UIColor.white.cgColor
        currentPriceLayer.lineWidth = 1
        currentPriceLayer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
    }
    
    func setupLineChart() {
        guard prices.count >= 2 else {
            lineChart.path = nil
            currentPriceLayer.path = nil
            pulseLayer.path = nil
            currentPriceLayer.removeAllAnimations()
            pulseLayer.removeAllAnimations()
            return
        }
        
        let minPrice = prices.min() ?? 0
        let maxPrice = prices.max() ?? 1
        let range = max(maxPrice - minPrice, 1e-6)
        
        let inset = CGFloat(8)
        let width = bounds.width - inset * 2
        let height = bounds.height - inset * 2
        
        let path = UIBezierPath()
        let count = prices.count
        var lastPoint = CGPoint.zero
        for (index, price) in prices.enumerated() {
            let t = CGFloat(index) / CGFloat(count - 1)
            let x = inset + width * t
            let normalized = (price - minPrice) / range
            let y = inset + height * (1 - CGFloat(normalized))
            let point = CGPoint(x: x, y: y)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
            if index == count - 1 {
                lastPoint = point
            }
        }
        lineChart.path = path.cgPath
        updateCurrentPriceIndicator(at: lastPoint)
    }
    
    func updateCurrentPriceIndicator(at point: CGPoint) {
        // Точка
        currentPriceLayer.bounds = CGRect(x: 0, y: 0, width: radius * 2, height: radius * 2)
        currentPriceLayer.position = point
        currentPriceLayer.path = UIBezierPath(
            ovalIn: CGRect(x: 0, y: 0, width: radius * 2, height: radius * 2)
        ).cgPath
        // Пульс (важно: отдельные bounds/position)
        let pulseSize = pulseRadius * 2
        pulseLayer.bounds = CGRect(x: 0, y: 0, width: pulseSize, height: pulseSize)
        pulseLayer.position = point
        pulseLayer.path = UIBezierPath(
            ovalIn: CGRect(x: 0, y: 0, width: pulseSize, height: pulseSize)
        ).cgPath
        startPulseIfNeeded()
    }

    func startPulseIfNeeded() {
        guard pulseLayer.animation(forKey: "pulse.scale") == nil else { return }

        let scale = CABasicAnimation(keyPath: "transform.scale")
        scale.fromValue = 0.85
        scale.toValue = 1.15
        scale.duration = 0.8
        scale.autoreverses = true
        scale.repeatCount = .greatestFiniteMagnitude
        scale.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        let alpha = CABasicAnimation(keyPath: "opacity")
        alpha.fromValue = 1.0
        alpha.toValue = 0.5
        alpha.duration = 0.8
        alpha.autoreverses = true
        alpha.repeatCount = .greatestFiniteMagnitude
        alpha.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        pulseLayer.add(scale, forKey: "pulse.scale")
        pulseLayer.add(alpha, forKey: "pulse.alpha")
    }
}
