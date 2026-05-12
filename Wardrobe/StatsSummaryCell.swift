//
//  StatsSummaryCell.swift
//  end
//
//  Created by Shambhavi Gupta on 10/02/26.
//

import UIKit

class StatsSummaryCell: UICollectionViewCell {
    
    @IBOutlet weak var value: UILabel!
    @IBOutlet weak var itemtite: UILabel!
    @IBOutlet weak var itemLAbel: UILabel!
    @IBOutlet weak var valLabel: UILabel!
    @IBOutlet weak var totalvalLabel: UIView!
    @IBOutlet weak var totaltemLabel: UIView!
    private var didDetachFixedXibLayout = false

    override func awakeFromNib() {
            super.awakeFromNib()

            contentView.backgroundColor = .clear
            backgroundColor = .clear
            clipsToBounds = false
            contentView.clipsToBounds = false

            setupCard(totaltemLabel)
            setupCard(totalvalLabel)
            setupTextStyles()
        }

    override func layoutSubviews() {
        super.layoutSubviews()
        detachFixedXibLayoutIfNeeded()

        let outerInset: CGFloat = 0
        let gap: CGFloat = 20
        let cardHeight = min(104, max(0, contentView.bounds.height - 8))
        let cardWidth = floor((contentView.bounds.width - (outerInset * 2) - gap) / 2)
        let top = max(0, (contentView.bounds.height - cardHeight) / 2)

        totaltemLabel.frame = CGRect(x: outerInset, y: top, width: cardWidth, height: cardHeight)
        totalvalLabel.frame = CGRect(x: outerInset + cardWidth + gap, y: top, width: cardWidth, height: cardHeight)

        setupCard(totaltemLabel)
        setupCard(totalvalLabel)
    }

    private func detachFixedXibLayoutIfNeeded() {
        guard !didDetachFixedXibLayout else { return }
        didDetachFixedXibLayout = true

        [totaltemLabel, totalvalLabel].forEach { card in
            guard let card else { return }
            card.removeFromSuperview()
            card.translatesAutoresizingMaskIntoConstraints = true
            contentView.addSubview(card)
        }
    }

        // MARK: - Card Styling
//        func setupCard(_ card: UIView) {
//            card.backgroundColor = UIColor(red: 0.15, green: 0.15, blue: 0.16, alpha: 1)
//            card.layer.cornerRadius = 16
//
//            card.layer.borderWidth = 1
//            card.layer.borderColor = UIColor.white.withAlphaComponent(0.05).cgColor
//
//            card.layer.shadowColor = UIColor.black.cgColor
//            card.layer.shadowOpacity = 0.35
//            card.layer.shadowOffset = CGSize(width: 0, height: 6)
//            card.layer.shadowRadius = 10
//            card.layer.masksToBounds = false
//        }
    func setupCard(_ card: UIView) {
        applyStatsGradientCard(card, cornerRadius: 16)
    }

        // MARK: - Fonts
        func setupTextStyles() {
            
            itemtite.font = UIFont.systemFont(ofSize: 13, weight: .medium)
            itemtite.textColor = UIColor.lightGray
            
            value.font = UIFont.systemFont(ofSize: 13, weight: .medium)
            value.textColor = UIColor.lightGray
            
            valLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
            valLabel.textColor = .white
            
            itemLAbel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
            itemLAbel.textColor = .white
        }

        // MARK: - Data Fill
    func configure(totalItems: Int, availableFits: String) {
        itemtite.text = "Total Items"
        valLabel.text = "\(totalItems)"
        
        value.text = "Available Fits"
        itemLAbel.text = availableFits
    }
    }
