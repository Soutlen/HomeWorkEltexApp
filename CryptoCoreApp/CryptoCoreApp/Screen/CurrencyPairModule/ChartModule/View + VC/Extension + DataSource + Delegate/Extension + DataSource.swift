//
//  Extension + DataSource.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/20/26.
//

import UIKit

extension ChartView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        candles.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard
            let cell = collectionView.dequeueReusableCell(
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
