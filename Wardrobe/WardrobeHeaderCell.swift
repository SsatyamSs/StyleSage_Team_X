//
//  HeaderCell.swift
//  end
//
//  Created by geu on 10/02/26.
//

import UIKit

class WardrobeHeaderCell: UICollectionViewCell {
    var onStatsTapped: (() -> Void)?
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    @IBAction func statsTapped(_ sender: UIButton) {
        onStatsTapped?()
    }
}
