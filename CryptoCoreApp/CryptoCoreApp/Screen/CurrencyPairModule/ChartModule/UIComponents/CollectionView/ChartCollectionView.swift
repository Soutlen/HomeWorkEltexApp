//
//  ChartCollectionView.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/25/26.
//

import UIKit

final class ChartCollectionView: UICollectionView {
    var onSelectCandle: ((Int) -> Void)?
    var onLongPressCandle: ((Int) -> Void)?
    
    private(set) var candles: [CandleModel] = []
    private(set) var selectedIndex: Int = 0
    
    init() {
        super.init(frame: .zero, collectionViewLayout: CandleCollectionViewLayout())
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with candles: [CandleModel], selectedIndex: Int) {
        self.candles = candles
        self.selectedIndex = selectedIndex
        reloadData()
    }
}

private extension ChartCollectionView {
    func setupUI() {
        backgroundColor = UIColor.black.withAlphaComponent(0.08)
        layer.cornerRadius = 12
        showsHorizontalScrollIndicator = false
        
        register(
            CandleCollectionViewCell.self,
            forCellWithReuseIdentifier: CandleCollectionViewCell.reuseIdentifier
        )
        
        dataSource = self
        delegate = self
        
        let longPress = UILongPressGestureRecognizer(
            target: self,
            action: #selector(handleLongPress(_:))
        )
        addGestureRecognizer(longPress)
    }
    
    @objc func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let point = gesture.location(in: self)
        guard let indexPath = indexPathForItem(at: point) else { return }
        onLongPressCandle?(indexPath.item)
    }
}

extension ChartCollectionView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        candles.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = dequeueReusableCell(
            withReuseIdentifier: CandleCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? CandleCollectionViewCell
        else {
            return UICollectionViewCell()
        }
        
        let candle = candles[indexPath.item]
        let isSelected = indexPath.item == selectedIndex
        let maxRange = candles.map { $0.highCandel - $0.lowCandel }.max() ?? 1
        let scale = CGFloat(120 / max(maxRange, 1))
        
        cell.configure(with: candle, scale: scale, isSelected: isSelected)
        return cell
    }
    
    
}

extension ChartCollectionView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onSelectCandle?(indexPath.item)
    }
}
