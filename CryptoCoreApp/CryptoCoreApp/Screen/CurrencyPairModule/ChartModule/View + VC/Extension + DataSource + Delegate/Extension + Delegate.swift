//
//  Extension + Delegate.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/20/26.
//

import UIKit

extension ChartView: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onSelectCandle?(indexPath.item)
    }
}
