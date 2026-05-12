//
//  FavoritesCollectionViewController.swift
//  end
//
//  Created by Udit Singh Bisht on 16/03/26.
//

import UIKit

class FavoritesCollectionViewController: UICollectionViewController, UICollectionViewDelegateFlowLayout {

    var items: [ClothingItem] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark

        title = "Favorites"

        // load favourite items
        items = WardrobeStore.shared.getFavouriteItems()

        applyTheme()

        collectionView.register(
            UINib(nibName: "OutfitItemCell", bundle: nil),
            forCellWithReuseIdentifier: "OutfitItemCell"
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        items = WardrobeStore.shared.getFavouriteItems()
        applyTheme()
        collectionView.reloadData()
    }

    private func applyTheme() {
        view.backgroundColor = WardrobeTheme.background(traitCollection)
        collectionView.backgroundColor = WardrobeTheme.background(traitCollection)
        navigationController?.navigationBar.tintColor = WardrobeTheme.accent(traitCollection)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: WardrobeTheme.title(traitCollection)]
        navigationController?.navigationBar.barTintColor = WardrobeTheme.background(traitCollection)
    }

    // MARK: - DATA SOURCE

    override func collectionView(_ collectionView: UICollectionView,
                                 numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    override func collectionView(_ collectionView: UICollectionView,
                                 cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "OutfitItemCell",
            for: indexPath
        ) as! OutfitItemCell

        let item = items[indexPath.item]

        // FIXED
        cell.configure(with: item, showHeart: true)

        return cell
    }

    // MARK: - LAYOUT

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = (collectionView.frame.width - 24) / 2
        return CGSize(width: width, height: 220)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
}
