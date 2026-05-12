//
//  OptionSelectionCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 16/03/26.
//

import UIKit
final class OptionSelectionCell: UICollectionViewCell {
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var containerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()

        containerView.layer.borderWidth = 1.2
        containerView.layer.borderColor = UIColor(white: 0.3, alpha: 1).cgColor
        containerView.backgroundColor = UIColor(white: 0.15, alpha: 1)

        containerView.clipsToBounds = true   // 🔥 IMPORTANT
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        containerView.layer.cornerRadius = containerView.bounds.height / 2
    }

       func configure(title: String, isSelected: Bool) {
           titleLabel.text = title

           layoutIfNeeded()

           if isSelected {
               containerView.backgroundColor = UIColor(red: 0.48, green: 0.13, blue: 0.82, alpha: 0.82)
               containerView.layer.borderColor = UIColor(red: 0.78, green: 0.35, blue: 1.0, alpha: 1).cgColor
               titleLabel.textColor = .white
           } else {
               containerView.backgroundColor = UIColor(red: 0.10, green: 0.07, blue: 0.18, alpha: 0.86)
               containerView.layer.borderColor = UIColor(red: 0.42, green: 0.22, blue: 0.70, alpha: 0.58).cgColor
               titleLabel.textColor = UIColor(white: 0.9, alpha: 1)
           }
       }

       override func prepareForReuse() {
           super.prepareForReuse()
           containerView.backgroundColor = UIColor(red: 0.10, green: 0.07, blue: 0.18, alpha: 0.86)
           containerView.layer.borderColor = UIColor(red: 0.42, green: 0.22, blue: 0.70, alpha: 0.58).cgColor
           titleLabel.textColor = UIColor(white: 0.9, alpha: 1)
       }
   }
