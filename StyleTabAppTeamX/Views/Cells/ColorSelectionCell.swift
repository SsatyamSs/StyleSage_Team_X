//
//  ColorSelectionCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 16/03/26.
//

import UIKit
final class ColorSelectionCell: UICollectionViewCell {

    @IBOutlet weak var colorView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()

        colorView.layer.cornerRadius = colorView.frame.height / 2
        colorView.clipsToBounds = true
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        colorView.layer.cornerRadius = colorView.frame.height / 2
    }

    func configure(color: UIColor, isSelected: Bool) {
        colorView.backgroundColor = color

        if isSelected {
            colorView.layer.borderWidth = 3
            colorView.layer.borderColor = UIColor(red: 0.78, green: 0.35, blue: 1.0, alpha: 1).cgColor
        } else {
            colorView.layer.borderWidth = 0
        }
    }
}
