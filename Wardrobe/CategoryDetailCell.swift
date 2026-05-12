//
//  CategoryDetailCell.swift
//  end
//
//  Created by geu on 27/03/26.
//

import UIKit

class CategoryDetailCell: UICollectionViewCell {

    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var stackView: UIStackView!
    
    private var didPrepareLayout = false

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }
    override func preferredLayoutAttributesFitting(_ layoutAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        
        setNeedsLayout()
        layoutIfNeeded()
        
        let size = contentView.systemLayoutSizeFitting(
            CGSize(width: layoutAttributes.size.width,
                   height: UIView.layoutFittingCompressedSize.height)
        )
        
        var frame = layoutAttributes
        frame.size.height = ceil(size.height)
        
        return frame
    }

    private func setupUI() {
        contentView.backgroundColor = .clear
        backgroundColor = .clear
        clipsToBounds = false
        contentView.clipsToBounds = false
        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = 18
        containerView.layer.shadowOpacity = 0
        stackView.axis = .vertical
        stackView.spacing = 14
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyStatsGradientCard(containerView, cornerRadius: 18)
    }

    func configure(category: CategoryType) {
        let store = WardrobeStore.shared
        let items = store.items(for: category)
        rebuildContent(category: category, items: items, store: store)
    }

    private func rebuildContent(category: CategoryType, items: [ClothingItem], store: WardrobeStore) {
        stackView.arrangedSubviews.forEach {
            stackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let categoryValue = items.reduce(0) { $0 + $1.price }
        let totalValue = max(1, store.wardrobeItems.reduce(0) { $0 + $1.price })
        let percent = Double(categoryValue) / Double(totalValue) * 100

        stackView.addArrangedSubview(makeMetricRow(
            leftTitle: "TOTAL PRICE",
            leftValue: currencyText(categoryValue),
            rightTitle: "% OF TOTAL VALUE",
            rightValue: String(format: "%.1f%%", percent)
        ))

        let grouped = groupedSubcategories(from: items)
        if !grouped.isEmpty {
            stackView.addArrangedSubview(sectionLabel("SUB-CATEGORIES"))
            stackView.addArrangedSubview(makeTileGrid(grouped.map { ($0.key, $0.value) }))
        }

        stackView.addArrangedSubview(sectionLabel("INSIGHTS"))
        stackView.addArrangedSubview(makeInsightsGrid(for: items, category: category))
    }

    private func groupedSubcategories(from items: [ClothingItem]) -> [(key: String, value: Int)] {
        let grouped = Dictionary(grouping: items, by: { $0.subCategory })
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        return Array(grouped.prefix(4))
    }

    private func makeTileGrid(_ entries: [(String, Int)]) -> UIStackView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 12

        for start in stride(from: 0, to: entries.count, by: 3) {
            let rowEntries = Array(entries[start..<min(start + 3, entries.count)])
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 12
            rowStack.distribution = .fillEqually
            rowStack.heightAnchor.constraint(equalToConstant: 90).isActive = true

            rowEntries.forEach { name, count in
                rowStack.addArrangedSubview(makeInfoTile(title: name, value: "\(count)", valueSize: 30))
            }
            while rowStack.arrangedSubviews.count < 3 {
                rowStack.addArrangedSubview(UIView())
            }
            grid.addArrangedSubview(rowStack)
        }
        return grid
    }

    private func makeInsightsGrid(for items: [ClothingItem], category: CategoryType) -> UIStackView {
        let rows = UIStackView()
        rows.axis = .vertical
        rows.spacing = 12

        let entries = [
            ("TOP COLOUR", topValue(items.map { $0.color })),
            ("LEAST PICKED", items.min(by: { $0.timesWorn < $1.timesWorn })?.name ?? "-"),
            ("AVAILABLE FITS", "\(items.filter { $0.status == "Available" }.count)/\(max(items.count, 1))"),
            ("TOP BRAND", topValue(items.map { $0.brand }))
        ]

        for start in stride(from: 0, to: entries.count, by: 2) {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 12
            row.distribution = .fillEqually
            row.heightAnchor.constraint(equalToConstant: 86).isActive = true
            entries[start..<min(start + 2, entries.count)].forEach { title, value in
                row.addArrangedSubview(makeInfoTile(title: title, value: value, valueSize: 17))
            }
            rows.addArrangedSubview(row)
        }
        return rows
    }

    private func makeMetricRow(leftTitle: String, leftValue: String, rightTitle: String, rightValue: String) -> UIStackView {
        let row = UIStackView(arrangedSubviews: [
            makeMetricStack(title: leftTitle, value: leftValue),
            makeMetricStack(title: rightTitle, value: rightValue)
        ])
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.spacing = 16
        return row
    }

    private func makeMetricStack(title: String, value: String) -> UIStackView {
        let titleLabel = sectionLabel(title)
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.textColor = .white
        valueLabel.font = UIFont.systemFont(ofSize: 31, weight: .bold)
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.72

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 6
        return stack
    }

    private func makeInfoTile(title: String, value: String, valueSize: CGFloat) -> UIView {
        let card = UIView()
        applyStatsGradientCard(card, cornerRadius: 14)

        let valueLabel = UILabel()
        valueLabel.text = value.isEmpty ? "-" : value
        valueLabel.textColor = .white
        valueLabel.font = UIFont.systemFont(ofSize: valueSize, weight: .bold)
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.72

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = UIColor(white: 0.68, alpha: 1)
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7

        let stack = UIStackView(arrangedSubviews: valueSize > 20 ? [valueLabel, titleLabel] : [titleLabel, valueLabel])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 8
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            stack.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])

        return card
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor(white: 0.68, alpha: 1)
        label.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        return label
    }

    private func topValue(_ values: [String]) -> String {
        Dictionary(grouping: values.filter { !$0.isEmpty }, by: { $0 })
            .max(by: { $0.value.count < $1.value.count })?.key ?? "-"
    }

    private func currencyText(_ value: Double) -> String {
        "$\(Int(value).formattedWithSeparator)"
    }
}

private extension Int {
    var formattedWithSeparator: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}
