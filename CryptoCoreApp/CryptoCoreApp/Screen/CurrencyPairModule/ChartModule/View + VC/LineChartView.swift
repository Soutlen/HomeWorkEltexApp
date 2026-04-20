//
//  LineChartView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/19/26.
//

import UIKit

final class LineChartView: UIView {
    
    private let lineChart = CAShapeLayer()
    private var prices: [Double] = []
    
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
    }
    
    func addSubviews() {
        layer.addSublayer(lineChart)
        lineChart.fillColor = UIColor.clear.cgColor
        lineChart.strokeColor = UIColor.blue.cgColor
        lineChart.lineWidth = 2
        lineChart.lineJoin = .round
    }
    
    func setupLineChart() {
        lineChart.frame = bounds
        
        guard prices.count >= 2 else {
            lineChart.path = nil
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
        }
        
        lineChart.path = path.cgPath
    }
}
