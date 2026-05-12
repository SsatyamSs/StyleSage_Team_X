//
//  SubCategoryBoxCell.swift
//  end
//
//  Created by Udit Singh Bisht on 15/02/26.
//

import UIKit

class SubCategoryBoxCell: UICollectionViewCell {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var boxView: UIView!
    override func awakeFromNib() {
            super.awakeFromNib()

            boxView.backgroundColor = UIColor(red: 0.18, green: 0.18, blue: 0.19, alpha: 1)
            boxView.layer.cornerRadius = 14

            countLabel.textColor = .white
            countLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)

            nameLabel.textColor = .lightGray
            nameLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            boxView.layer.borderWidth = 1
            boxView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
            boxView.layer.shadowOpacity = 0
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            boxView.layer.sublayers?
                .filter { $0.name == "wardrobePurpleGlowGradient" }
                .forEach { $0.removeFromSuperlayer() }
            boxView.backgroundColor = UIColor(red: 0.16, green: 0.16, blue: 0.17, alpha: 1)
            boxView.layer.borderWidth = 1
            boxView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
            boxView.layer.shadowOpacity = 0
        }

        func configure(name: String, count: Int) {
            countLabel.text = "\(count)"
            nameLabel.text = name
        }
    }
