//
//  InsightsCell.swift
//  end
//
//  Created by Shambhavi Gupta on 10/02/26.
//

import UIKit

class InsightsCell: UICollectionViewCell {

    // MARK: - IBOutlets
    
    @IBOutlet weak var CardView: UIView!
    @IBOutlet weak var availabefit: UILabel!
    @IBOutlet weak var topcolour: UILabel!
    @IBOutlet weak var leastpicked: UILabel!
   
    @IBOutlet weak var titleTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var Maintitle: UILabel!
    @IBOutlet weak var Availablefitsbox: UIView!
    @IBOutlet weak var Leastpickedbox: UIView!
    @IBOutlet weak var Topbrandbox: UIView!
    @IBOutlet weak var Topcolourbox: UIView!
    @IBOutlet weak var topbrand: UILabel!
    private var usesContainerStyle = true
    private var didDetachFixedXibLayout = false
    // MARK: - Configure Data
        
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // cell transparent
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        clipsToBounds = false
        contentView.clipsToBounds = false

        // MAIN CARD
        applyStatsGradientCard(CardView, cornerRadius: 20)
       
        styleBoxes()
        styleLabels()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if usesContainerStyle {
            detachFixedXibLayoutIfNeeded()
            CardView.frame = contentView.bounds
            applyStatsGradientCard(CardView, cornerRadius: 20)
        }
        styleBoxes()
    }

    private func detachFixedXibLayoutIfNeeded() {
        guard !didDetachFixedXibLayout else { return }
        didDetachFixedXibLayout = true
        CardView.removeFromSuperview()
        CardView.translatesAutoresizingMaskIntoConstraints = true
        contentView.addSubview(CardView)
    }

    private func styleLabels() {
        
        let valueLabels = [topcolour, topbrand, leastpicked, availabefit]
        
        valueLabels.forEach { label in
            label?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            label?.textColor = .white
            label?.numberOfLines = 2
            label?.lineBreakMode = .byWordWrapping
            label?.adjustsFontSizeToFitWidth = true
            label?.minimumScaleFactor = 0.78
            label?.clipsToBounds = true
        }

        [(Topcolourbox, topcolour),
         (Topbrandbox, topbrand),
         (Leastpickedbox, leastpicked),
         (Availablefitsbox, availabefit)].forEach { box, label in
            guard let box, let label else { return }
            constrainInsightLabel(label, in: box)
        }
    }
    func hideTitle() {
        Maintitle.isHidden = true   // connect this IBOutlet if not already
    }
    func removeTitleCompletely() {
        Maintitle.isHidden = true
        
        // 🔥 REMOVE ALL SPACE
        titleTopConstraint.constant = 0
        topConstraint.constant = 0
    }
    func reduceTopSpacing() {
        mainStackView.spacing = 8
    }
    func removeContainerStyle() {
        usesContainerStyle = false
        CardView.backgroundColor = .clear
        CardView.layer.cornerRadius = 0
        CardView.layer.borderWidth = 0
        CardView.layer.shadowOpacity = 0
        CardView.layer.sublayers?
            .filter { $0.name == "wardrobePurpleGlowGradient" }
            .forEach { $0.removeFromSuperlayer() }
    }
    func removeTopPadding() {
        topConstraint.constant = 0
    }
    private func styleBoxes() {
        let boxes = [Topcolourbox, Leastpickedbox, Topbrandbox, Availablefitsbox]
        boxes.forEach { box in
            guard let box else { return }
            applyStatsGradientCard(box, cornerRadius: 14)
        }
    }

    private func constrainInsightLabel(_ label: UILabel, in box: UIView) {
        let existing = box.constraints.contains { $0.identifier == "wardrobeInsightValueContainment" }
        guard !existing else { return }

        let trailing = label.trailingAnchor.constraint(lessThanOrEqualTo: box.trailingAnchor, constant: -12)
        trailing.identifier = "wardrobeInsightValueContainment"
        let bottom = label.bottomAnchor.constraint(lessThanOrEqualTo: box.bottomAnchor, constant: -8)
        bottom.identifier = "wardrobeInsightValueContainment"
        NSLayoutConstraint.activate([trailing, bottom])
    }

        override func prepareForReuse() {
            super.prepareForReuse()
            
            topcolour.text = "-"
            topbrand.text = "-"
            leastpicked.text = "-"
            availabefit.text = "-"
        }

        func configure(with items: [ClothingItem]) {
            
            guard !items.isEmpty else { return }
            
            // TOP COLOUR
            let colors = items.map { $0.color }
            let topColor = Dictionary(grouping: colors, by: { $0 })
                .max(by: { $0.value.count < $1.value.count })?.key
            
            topcolour.text = topColor ?? "-"
            
            // TOP BRAND
            let brands = items.map { $0.brand }
            let topBrand = Dictionary(grouping: brands, by: { $0 })
                .max(by: { $0.value.count < $1.value.count })?.key
            
            topbrand.text = topBrand ?? "-"
            
            // LEAST PICKED
            let leastPickedItem = items.min(by: { $0.timesWorn < $1.timesWorn })
            leastpicked.text = leastPickedItem?.name ?? "-"
            
            // AVAILABLE FITS
            let available = items.filter { $0.status == "Available" }.count
            availabefit.text = "\(available)/\(items.count)"
        }
    }
