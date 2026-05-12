//
//  OutfitItemsCell.swift
//  StyleTabAppTeamX

import UIKit

final class OutfitItemsCell: UICollectionViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var stackView: UIStackView!

    override func awakeFromNib() {
        super.awakeFromNib()

        titleLabel.text = "ITEMS IN THIS OUTFIT"
        titleLabel.textColor = .lightGray
        titleLabel.font = UIFont.systemFont(ofSize: 12)

        contentView.backgroundColor = UIColor(white: 0.1, alpha: 1)
        contentView.layer.cornerRadius = 16
    }

    func configure(items: [(name: String, imageName: String)]) {

        // 🔥 Clear old views
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // 🔥 Add new items
        for item in items {
            let view = createItemView(name: item.name, imageName: item.imageName)
            stackView.addArrangedSubview(view)
        }
    }

    private func createItemView(name: String, imageName: String) -> UIView {

        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 6
        container.alignment = .center

        let img = UIImageView()

        img.image = ImageStorage.loadWardrobeImage(named: imageName)

        img.backgroundColor = .white
        img.layer.cornerRadius = 12
        img.clipsToBounds = true
        img.contentMode = .scaleAspectFit

        img.translatesAutoresizingMaskIntoConstraints = false
        img.widthAnchor.constraint(equalToConstant: 80).isActive = true
        img.heightAnchor.constraint(equalToConstant: 80).isActive = true

        let label = UILabel()
        label.text = name
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 12)
        label.textAlignment = .center

        container.addArrangedSubview(img)
        container.addArrangedSubview(label)

        return container
    }
}
