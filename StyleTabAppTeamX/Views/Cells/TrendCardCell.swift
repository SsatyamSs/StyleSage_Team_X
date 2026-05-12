//
//  TrendCardCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 10/02/26.
//

import UIKit

final class TrendCardCell: UICollectionViewCell {
    @IBOutlet weak var imageView: UIImageView!
       @IBOutlet weak var titleLabel: UILabel!
       @IBOutlet weak var trendyTagView: UIView!

    override func awakeFromNib() {
           super.awakeFromNib()
        imageView.tintColor = .systemPurple

           contentView.layer.cornerRadius = 16
           contentView.clipsToBounds = true

           imageView.contentMode = .scaleAspectFill
           imageView.clipsToBounds = true

           trendyTagView.layer.cornerRadius = 10
           trendyTagView.clipsToBounds = true
       }

       func configure(image: UIImage?, title: String, isTrending: Bool) {
           imageView.image = image
           titleLabel.text = title
           trendyTagView.isHidden = !isTrending
       }
   }
