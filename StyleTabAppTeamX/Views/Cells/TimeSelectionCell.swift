
//  TimeSelectionCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 19/03/26.
//
import UIKit

final class TimeSelectionCell: UICollectionViewCell {

    // MARK: - IBOutlets


    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    
        override func awakeFromNib() {
            super.awakeFromNib()

            containerView.layer.borderWidth = 1.2
            containerView.layer.borderColor = UIColor(red: 0.78, green: 0.35, blue: 1.0, alpha: 1).cgColor
            containerView.backgroundColor = UIColor(red: 0.48, green: 0.13, blue: 0.82, alpha: 0.62)

            containerView.clipsToBounds = true
            containerView.layer.cornerCurve = .continuous

            titleLabel.textColor = .white
            titleLabel.font = .systemFont(ofSize: 15, weight: .medium)
            titleLabel.textAlignment = .center
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            containerView.layer.cornerRadius = containerView.bounds.height / 2
        }

        func configure(title: String) {
            titleLabel.text = title
            setNeedsLayout()
        }
    }
