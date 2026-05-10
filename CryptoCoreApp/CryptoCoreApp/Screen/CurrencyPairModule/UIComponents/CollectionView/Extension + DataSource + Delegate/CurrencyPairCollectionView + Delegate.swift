//
//  Extension + Delegate.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/24/26.
//

import UIKit

extension CurrencyPairCollectionView: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        guard indexPath.item < currencies.count else { return }

        let currency = currencies[indexPath.item]
        
        guard let cell = collectionView.cellForItem(at: indexPath) as? CurrencyPairCollectionViewCell else {
            presenter?.chooseCurrency(currency)
            collectionView.deselectItem(at: indexPath, animated: true)
            return
        }
        
        cell.animateSelectionFeedback { [ weak self ] in
            self?.presenter?.chooseCurrency(currency)
            collectionView.deselectItem(at: indexPath, animated: true)
        }
    }
}
