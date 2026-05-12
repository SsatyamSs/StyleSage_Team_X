
//  CategoryBreakdownCell.swift
//  end
//
//  Created by Shambhavi Gupta on 10/02/26.
//
import UIKit

class CategoryBreakdownCell: UICollectionViewCell {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var CardView: UIView!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    let categories: [CategoryType] = [.upper, .bottoms, .dresses, .shoes, .accessories]
    private(set) var currentHeight: CGFloat = 500
    var onHeightChanged: (() -> Void)?
    
    private var expandedCategories: Set<String> = []
    
    private var dataSource: UICollectionViewDiffableDataSource<Int, String>!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        clipsToBounds = false
        contentView.clipsToBounds = false
        setupCardStyle()
        setupLayout()
        setupDataSource()
        applySnapshot()
    }
    
    private func setupCardStyle() {
        contentView.backgroundColor = .clear
        backgroundColor = .clear

        applyStatsGradientCard(CardView, cornerRadius: 20)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyStatsGradientCard(CardView, cornerRadius: 20)
    }

    private func setupLayout() {
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(60)
            )

            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(60)
            )

            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let group = NSCollectionLayoutGroup.vertical(
                layoutSize: groupSize,
                subitems: [item]
            )

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 2
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 7,
                leading: 12,
                bottom: 10,
                trailing: 12
            )

            return section
        }
        
        collectionView.collectionViewLayout = layout
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        
        collectionView.register(
            UINib(nibName: "CategoryRowCell", bundle: nil),
            forCellWithReuseIdentifier: "CategoryRowCell"
        )
        collectionView.register(
            UINib(nibName: "CategoryDetailCell", bundle: nil),
            forCellWithReuseIdentifier: "CategoryDetailCell"
        )
    }

    private func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, String>(
            collectionView: collectionView
        ) { [weak self] collectionView, indexPath, itemID in
            
            guard let self = self else { return UICollectionViewCell() }
            
            let isDetail = itemID.hasSuffix("_detail")
            let rawValue = itemID.replacingOccurrences(of: "_detail", with: "")
            
            guard let category = CategoryType(rawValue: rawValue) else {
                return UICollectionViewCell()
            }
            
            if isDetail {
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "CategoryDetailCell",
                    for: indexPath
                ) as! CategoryDetailCell
                
                cell.configure(category: category)
                return cell
                
            } else {
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "CategoryRowCell",
                    for: indexPath
                ) as! CategoryRowCell
                
                cell.configure(category: category)
                
                let isExpanded = self.expandedCategories.contains(category.rawValue)
                cell.setExpanded(isExpanded)
                
                cell.chevronButton.removeTarget(nil, action: nil, for: .allEvents)
                cell.chevronButton.tag = self.categories.firstIndex(of: category) ?? 0
                
                cell.chevronButton.addTarget(
                    self,
                    action: #selector(self.toggleExpand(_:)),
                    for: .touchUpInside
                )
                
                return cell
            }
        }
    }
    
    private func applySnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, String>()
        snapshot.appendSections([0])

        for category in categories {
            snapshot.appendItems([category.rawValue])
            if expandedCategories.contains(category.rawValue) {
                snapshot.appendItems(["\(category.rawValue)_detail"])
            }
        }

        dataSource.apply(snapshot, animatingDifferences: false)

        var reconfigSnapshot = dataSource.snapshot()
        reconfigSnapshot.reconfigureItems(categories.map { $0.rawValue })
        dataSource.apply(reconfigSnapshot, animatingDifferences: false)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }

                self.collectionView.layoutIfNeeded()
                let newHeight = self.collectionView.contentSize.height
                if newHeight > 0 {
                    self.currentHeight = newHeight
                    self.collectionViewHeight.constant = newHeight
                }
                self.onHeightChanged?()
            }
        }
    }
    
    @objc private func toggleExpand(_ sender: UIButton) {
        let category = categories[sender.tag]
        
        if expandedCategories.contains(category.rawValue) {
            expandedCategories.remove(category.rawValue)
        } else {
            expandedCategories.insert(category.rawValue)
        }
        
        applySnapshot()
    }
}
