//
//  ColorSectionCell.swift
//  end
//
//  Created by Udit Singh Bisht on 17/03/26.
//

import UIKit

class ColorSectionCell: UICollectionViewCell {

    

    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    private weak var cardView: UIView?
    var onColorSelected: (([String]) -> Void)?
            var onAddColorTapped: (() -> Void)?
         
            private var colors: [String] = []
            private var colorMap: [String: UIColor] = [:]
            private var selectedColor: String?
            var selectedColors: [String] = []
         
            override func awakeFromNib() {
                super.awakeFromNib()
                backgroundColor = .clear
                contentView.backgroundColor = .clear
     
                if let cardView = contentView.subviews.first {
                    self.cardView = cardView
                    cardView.layer.cornerRadius = 20
                    cardView.layer.cornerCurve = .continuous
                    styleTitleLabels(in: cardView)
                    applyTheme(to: cardView)
                }
                setupCollectionView()
            }

            private func styleTitleLabels(in view: UIView) {
                view.subviews.forEach { subview in
                    if let label = subview as? UILabel {
                        if let text = label.text, !text.isEmpty {
                            label.text = text.uppercased()
                        }
                        label.font = UIFont.systemFont(ofSize: 14, weight: .bold)
                        label.numberOfLines = 1
                        label.lineBreakMode = .byClipping
                        label.textColor = WardrobeTheme.title(traitCollection)
                        if let superview = label.superview {
                            if !label.constraints.contains(where: { $0.firstAttribute == .height }) {
                                let height = label.heightAnchor.constraint(equalToConstant: 20)
                                height.priority = .required
                                height.isActive = true
                            }
                            if !label.constraints.contains(where: { $0.firstAttribute == .trailing }) {
                                label.trailingAnchor.constraint(lessThanOrEqualTo: superview.trailingAnchor, constant: -16).isActive = true
                            }
                        }
                    } else {
                        styleTitleLabels(in: subview)
                    }
                }
            }

            private func applyTheme(to cardView: UIView) {
                applyGlassCard(cardView, cornerRadius: 20)
            }
         
            private func setupCollectionView() {
                collectionView.backgroundColor = .clear
                collectionView.isScrollEnabled = false
                collectionView.delegate = self
                collectionView.dataSource = self
                collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "ColorDot")
                collectionView.setCollectionViewLayout(createLayout(), animated: false)
            }
         
            private func createLayout() -> UICollectionViewLayout {
                let layout = UICollectionViewFlowLayout()
                layout.scrollDirection = .vertical
                layout.itemSize = CGSize(width: 36, height: 36)
                layout.minimumInteritemSpacing = 10
                layout.minimumLineSpacing = 10
                layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
                return layout
            }
         
            func configure(colors: [String], selectedColor: String? = nil, showAddButton: Bool = true) {
                self.colors = showAddButton ? colors + ["__add__"] : colors
                if !selectedColors.isEmpty {
                    self.selectedColor = selectedColors.first
                } else if let selectedColor, !selectedColor.isEmpty {
                    let normalized = selectedColor.hasPrefix("#")
                        ? selectedColor.uppercased()
                        : selectedColor.lowercased()
                    self.selectedColor = normalized

                    if normalized.hasPrefix("#"), !self.colors.contains(normalized) {
                        let insertAt = max(0, self.colors.count - (showAddButton ? 1 : 0))
                        self.colors.insert(normalized, at: insertAt)
                    }
                } else {
                    self.selectedColor = nil
                }
                collectionView.reloadData()
                recalculateHeight()
            }
         
            // ✅ Called ONLY when user taps Done — colour is confirmed
            func confirmCustomColor(hex: String, uiColor: UIColor) {
                let insertAt = max(0, colors.count - 1)
                colors.insert(hex, at: insertAt)
                colorMap[hex] = uiColor
                selectedColor = hex
                onColorSelected?([hex])
                collectionView.reloadData()
                recalculateHeight()
            }
         
            // ✅ Dynamically recalculates and expands card height
            func recalculateHeight() {
                let dotSize: CGFloat = 36
                let spacing: CGFloat = 10
                let inset: CGFloat = 32
                let usableWidth = max(1, (bounds.width > 0 ? bounds.width : UIScreen.main.bounds.width - 56) - inset)
                let itemsPerRow = max(1, Int((usableWidth + spacing) / (dotSize + spacing)))
                let rows = Int(ceil(Double(colors.count) / Double(itemsPerRow)))
                let newHeight = CGFloat(rows) * dotSize + CGFloat(max(rows - 1, 0)) * spacing
                heightConstraint?.constant = newHeight
         
                // Tell parent collection view to relayout this cell
                DispatchQueue.main.async {
                    var view: UIView? = self.superview
                    while view != nil {
                        if let cv = view as? UICollectionView {
                            cv.collectionViewLayout.invalidateLayout()
                            break
                        }
                        view = view?.superview
                    }
                }
            }
         
            override func layoutSubviews() {
                super.layoutSubviews()
                if let cardView {
                    applyTheme(to: cardView)
                }
                recalculateHeight()
            }
        }
         
        // MARK: - UICollectionViewDelegate & DataSource
        extension ColorSectionCell: UICollectionViewDelegate, UICollectionViewDataSource {
         
            func collectionView(_ collectionView: UICollectionView,
                                numberOfItemsInSection section: Int) -> Int { colors.count }
         
            func collectionView(_ collectionView: UICollectionView,
                                cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ColorDot", for: indexPath)
                let colorName = colors[indexPath.item]
                cell.contentView.subviews.forEach { $0.removeFromSuperview() }
         
                if colorName == "__add__" {
                    cell.backgroundColor = WardrobeTheme.controlFill(traitCollection)
                    cell.layer.cornerRadius = 18
                    cell.clipsToBounds = true
                    cell.layer.borderWidth = 1
                    cell.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).cgColor
                    let lbl = UILabel()
                    lbl.text = "+"
                    lbl.textColor = WardrobeTheme.title(traitCollection)
                    lbl.font = .systemFont(ofSize: 20, weight: .medium)
                    lbl.textAlignment = .center
                    lbl.translatesAutoresizingMaskIntoConstraints = false
                    cell.contentView.addSubview(lbl)
                    NSLayoutConstraint.activate([
                        lbl.centerXAnchor.constraint(equalTo: cell.contentView.centerXAnchor),
                        lbl.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
                    ])
                    return cell
                }
         
                cell.backgroundColor = colorMap[colorName] ?? colorFromString(colorName)
                cell.layer.cornerRadius = 18
                cell.clipsToBounds = true
         
                let isSelected = selectedColors.isEmpty
                    ? (colorName == selectedColor)
                    : selectedColors.contains(colorName)
                cell.layer.borderWidth = isSelected ? 2.5 : 1
                cell.layer.borderColor = isSelected ? WardrobeTheme.accent(traitCollection).cgColor : WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.45).cgColor
                cell.layer.shadowColor = isSelected ? WardrobeTheme.accent(traitCollection).cgColor : UIColor.clear.cgColor
                cell.layer.shadowOpacity = isSelected ? 0.35 : 0
                cell.layer.shadowRadius = isSelected ? 8 : 0
                cell.layer.shadowOffset = .zero
                return cell
            }
         
            func collectionView(_ collectionView: UICollectionView,
                                didSelectItemAt indexPath: IndexPath) {
                let colorName = colors[indexPath.item]
                if colorName == "__add__" { onAddColorTapped?(); return }
         
                if selectedColors.isEmpty {
                    selectedColor = colorName
                    onColorSelected?([colorName])
                } else {
                    if selectedColors.contains(colorName) { selectedColors.removeAll { $0 == colorName } }
                    else { selectedColors.append(colorName) }
                    selectedColor = selectedColors.last
                    onColorSelected?(selectedColors)
                }
                collectionView.reloadData()
            }
         
            func colorFromString(_ name: String) -> UIColor {
                if name.hasPrefix("#"), let color = hexColor(from: name) {
                    return color
                }

                switch name.lowercased() {
                case "black": return .black
                case "white": return .white
                case "blue": return .systemBlue
                case "green": return .systemGreen
                case "pink": return .systemPink
                case "purple": return .systemPurple
                case "brown": return .brown
                case "gray": return .gray
                case "yellow": return .systemYellow
                case "red": return .systemRed
                case "orange": return .systemOrange
                default: return .darkGray
                }
            }
            
            private func hexColor(from hex: String) -> UIColor? {
                let cleaned = hex.replacingOccurrences(of: "#", with: "")
                guard cleaned.count == 6, let value = Int(cleaned, radix: 16) else { return nil }

                let red = CGFloat((value >> 16) & 0xFF) / 255
                let green = CGFloat((value >> 8) & 0xFF) / 255
                let blue = CGFloat(value & 0xFF) / 255
                return UIColor(red: red, green: green, blue: blue, alpha: 1)
            }
    }
