//
//  RecentlyDeletedCell.swift
//  end
//
//  Created by Shambhavi Gupta on 10/02/26.
//

import UIKit

class RecentlyDeletedCell: UICollectionViewCell {

    @IBOutlet weak var restorebutton: UIButton!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var detailsLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    var currentItem: ClothingItem?
    var itemId: UUID?
        var onRestore: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()

        backgroundColor = .clear

        contentView.backgroundColor = .clear
        

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowOffset = CGSize(width: 0, height: 6)
        layer.shadowRadius = 10
        layer.masksToBounds = false
        restorebutton.layer.cornerRadius = 17
        restorebutton.backgroundColor = UIColor.systemPurple.withAlphaComponent(0.2)
        // For line below the cell
        let line = UIView()
        line.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        line.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(line)

        NSLayoutConstraint.activate([
            line.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            line.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            line.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            line.heightAnchor.constraint(equalToConstant: 0.6)
        ])
    }

        func configure(item: ClothingItem) {
            currentItem=item
            nameLabel.text = item.name
            detailsLabel.text = "\(item.category.rawValue) • \(item.brand)"
            priceLabel.text = "₹\(item.price)"
            itemId = item.id
        }

        @IBAction func restoreTapped(_ sender: UIButton) {
            guard let item = currentItem else { return }

                WardrobeStore.shared.restoreItem(id: item.id)

                onRestore?()
            }
            
    }
