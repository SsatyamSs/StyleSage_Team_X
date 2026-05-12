//
//  CategoryChipCell.swift
//  end
//
//  Created by geu on 19/02/26.
//

import UIKit

class CategoryChipCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    private let glassView = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
    var showsGlassEffect = true
    private var isSelectedState = false

    override func awakeFromNib() {
           super.awakeFromNib()
    
           backgroundColor = .clear
           contentView.backgroundColor = .clear
           containerView.backgroundColor = .clear
           titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
           titleLabel.numberOfLines = 1
           titleLabel.lineBreakMode = .byTruncatingTail
           titleLabel.adjustsFontSizeToFitWidth = true
           titleLabel.minimumScaleFactor = 0.88
           titleLabel.adjustsFontForContentSizeCategory = false
           titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
           titleLabel.setContentHuggingPriority(.required, for: .horizontal)
           glassView.isUserInteractionEnabled = false
           glassView.clipsToBounds = true
           glassView.contentView.backgroundColor = UIColor.white.withAlphaComponent(0.06)
           contentView.insertSubview(glassView, at: 0)
    
           contentView.layer.cornerRadius = 18
           contentView.layer.borderWidth = 1
           contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
           contentView.clipsToBounds = true
       }

       override func prepareForReuse() {
           super.prepareForReuse()
           showsGlassEffect = true
           glassView.isHidden = false
           isSelectedState = false
       }

       override func layoutSubviews() {
           super.layoutSubviews()
           glassView.frame = contentView.bounds
           glassView.isHidden = !showsGlassEffect
           glassView.layer.cornerRadius = contentView.bounds.height / 2
           contentView.layer.cornerRadius = contentView.bounds.height / 2
           applyTheme(selected: isSelectedState)
       }
    
       func configure(text: String, selected: Bool) {
           titleLabel.text = text
           titleLabel.textAlignment = .center
           titleLabel.font = UIFont.systemFont(ofSize: 15, weight: selected ? .semibold : .regular)
           isSelectedState = selected
           applyTheme(selected: selected)
       }
    
       func configureAddButton() {
           titleLabel.text = "+"
           titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .medium)
           applyTheme(selected: false)
       }

       private func applyTheme(selected: Bool) {
           let isDark = WardrobeTheme.isDark(traitCollection)
           titleLabel.textColor = selected ? (isDark ? .white : WardrobeTheme.title(traitCollection)) : WardrobeTheme.title(traitCollection)

           if selected {
               contentView.backgroundColor = WardrobeTheme.accentSoft(traitCollection).withAlphaComponent(0.86)
               contentView.layer.borderColor = WardrobeTheme.accent(traitCollection).withAlphaComponent(0.76).cgColor
               glassView.contentView.backgroundColor = showsGlassEffect
                   ? WardrobeTheme.accentSoft(traitCollection).withAlphaComponent(0.72)
                   : .clear
           } else {
               contentView.backgroundColor = showsGlassEffect
                   ? .clear
                   : WardrobeTheme.controlFill(traitCollection).withAlphaComponent(0.88)
               contentView.layer.borderColor = UIColor.white.withAlphaComponent(isDark ? 0.12 : 0.2).cgColor
               glassView.contentView.backgroundColor = showsGlassEffect
                   ? UIColor.black.withAlphaComponent(isDark ? 0.18 : 0.1)
                   : .clear
           }
       }

       override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
           setNeedsLayout()
           layoutIfNeeded()

           let targetSize = CGSize(width: UIView.layoutFittingCompressedSize.width, height: layoutAttributes.size.height)
           let fittedSize = contentView.systemLayoutSizeFitting(
               targetSize,
               withHorizontalFittingPriority: .fittingSizeLevel,
               verticalFittingPriority: .required
           )

           let attributes = layoutAttributes.copy() as! UICollectionViewLayoutAttributes
           attributes.size.width = ceil(max(layoutAttributes.size.width, fittedSize.width + 8))
           return attributes
       }
   }
