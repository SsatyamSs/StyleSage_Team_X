//
//  categoryRowcell.swift
//  end
//
//  Created by Udit Singh Bisht on 14/02/26.
//

import UIKit

class CategoryRowCell: UICollectionViewCell {

    @IBOutlet weak var rowCardView: UIView!
    @IBOutlet weak var progress: UIProgressView!
    @IBOutlet weak var MainLabel: UILabel!
    @IBOutlet weak var chevronButton: UIButton!
    @IBOutlet weak var percentLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        setupHeaderStyle()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        MainLabel.text = nil
        percentLabel.text = nil
        progress.setProgress(0, animated: false)
        chevronButton.imageView?.transform = .identity
    }

    private func setupHeaderStyle() {
        MainLabel.textColor = .white
        MainLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)

        percentLabel.textColor = UIColor.white.withAlphaComponent(0.65)
        percentLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        percentLabel.textAlignment = .right

        progress.progressTintColor = WardrobeTheme.accent(traitCollection)
        progress.trackTintColor = UIColor.white.withAlphaComponent(0.10)
        progress.layer.cornerRadius = 3
        progress.clipsToBounds = true

        chevronButton.tintColor = UIColor.white.withAlphaComponent(0.65)
        chevronButton.setImage(UIImage(systemName: "chevron.down"), for: .normal)

        rowCardView.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        rowCardView.layer.cornerRadius = 14
    }

    func configure(category: CategoryType) {
        let store = WardrobeStore.shared
        let totalItems = store.totalItems()
        let categoryItems = store.items(for: category)

        MainLabel.text = category.rawValue.capitalized
        percentLabel.text = "\(categoryItems.count)"

        guard totalItems > 0 else {
            progress.setProgress(0, animated: false)
            return
        }

        let percent = Float(categoryItems.count) / Float(totalItems)
        progress.setProgress(percent, animated: true)
    }

    func setExpanded(_ expanded: Bool) {
        let angle: CGFloat = expanded ? .pi : 0
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
            self.chevronButton.imageView?.transform = CGAffineTransform(rotationAngle: angle)
        }
    }

}
