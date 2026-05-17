//
//  Extension + DataSource.swift
//  CryptoCoreApp
//
//  Created by Евгений Глоба on 4/24/26.
//

import UIKit

extension CurrencyPairCollectionView: UICollectionViewDataSource {
    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return currencies.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = dequeueReusableCell(
            withReuseIdentifier: CurrencyPairCollectionViewCell.reuseIdentifier,
            for: indexPath
        ) as? CurrencyPairCollectionViewCell else { fatalError("Unexpected cell type") }

        let currency = currencies[indexPath.item]
        cell.configure(currency: currency)
        cell.delegate = self
        return cell
    }
}
