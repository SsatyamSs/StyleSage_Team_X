//
//  CategorySectionCell.swift
//  end
//
//  Created by geu on 20/02/26.
//

import UIKit

class CategorySectionCell: UICollectionViewCell {

    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var cardView: UIView!
    
    var items: [String] = []
       var selectedItems: Set<String> = []
       var onSelectionChanged: ((Set<String>) -> Void)?
       var onAddTapped: (() -> Void)?
       
       // sections where + should be hidden
       var hideAddButton: Bool = false

       override func awakeFromNib() {
           super.awakeFromNib()

           applyGlassCard(cardView, cornerRadius: 22)

           titleLabel.textColor = .white
           titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)

           collectionView.delegate = self
           collectionView.dataSource = self
           collectionView.isScrollEnabled = false
           collectionView.backgroundColor = .clear
           collectionView.setContentHuggingPriority(.required, for: .vertical)
           collectionView.setContentCompressionResistancePriority(.required, for: .vertical)
           collectionView.setCollectionViewLayout(createLayout(), animated: false)
           collectionView.register(
               UINib(nibName: "CategoryChipCell", bundle: nil),
               forCellWithReuseIdentifier: "CategoryChipCell"
           )
       }

       override func layoutSubviews() {
           super.layoutSubviews()
           applyGlassCard(cardView, cornerRadius: 22)
       }

       func configure(title: String, items: [String]) {
           titleLabel.text = title
           self.items = items
           collectionView.reloadData()
       }

       private func createLayout() -> UICollectionViewLayout {
           let itemSize = NSCollectionLayoutSize(
               widthDimension: .estimated(80),
               heightDimension: .absolute(36)
           )
           let item = NSCollectionLayoutItem(layoutSize: itemSize)

           let groupSize = NSCollectionLayoutSize(
               widthDimension: .fractionalWidth(1),
               heightDimension: .estimated(36)
           )
           let group = NSCollectionLayoutGroup.horizontal(
               layoutSize: groupSize,
               subitems: [item]
           )
           group.interItemSpacing = .fixed(8)

           let section = NSCollectionLayoutSection(group: group)
           section.interGroupSpacing = 8
           section.contentInsets = NSDirectionalEdgeInsets(
               top: 8, leading: 0, bottom: 12, trailing: 0
           )
           return UICollectionViewCompositionalLayout(section: section)
       }
   }

   extension CategorySectionCell: UICollectionViewDelegate, UICollectionViewDataSource {

       func collectionView(_ collectionView: UICollectionView,
                           numberOfItemsInSection section: Int) -> Int {
           // always include + in count
           return items.count + 1
       }

       func collectionView(_ collectionView: UICollectionView,
                           cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

           let cell = collectionView.dequeueReusableCell(
               withReuseIdentifier: "CategoryChipCell",
               for: indexPath
           ) as! CategoryChipCell

           if indexPath.item == items.count {
               cell.configureAddButton()
               // hide + for specific sections
               cell.isHidden = hideAddButton
           } else {
               let text = items[indexPath.item]
               let isSelected = selectedItems.contains(text)
               cell.configure(text: text, selected: isSelected)
               cell.isHidden = false
           }
           return cell
       }

       func collectionView(_ collectionView: UICollectionView,
                           didSelectItemAt indexPath: IndexPath) {

           if indexPath.item == items.count {
               if !hideAddButton { onAddTapped?() }
               return
           }

           let item = items[indexPath.item]
           if selectedItems.contains(item) {
               selectedItems.remove(item)
           } else {
               selectedItems.insert(item)
           }

           onSelectionChanged?(selectedItems)
           collectionView.reloadItems(at: [indexPath])
       }
   }
