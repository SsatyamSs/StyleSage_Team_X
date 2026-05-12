//
//  SectionHeaderView.swift
//  end
//
//  Created by Udit Singh Bisht on 19/03/26.
//

import UIKit

class SectionHeaderView: UICollectionReusableView {

    @IBOutlet weak var titleLabel: UILabel!
    var onChevronTapped: (() -> Void)?
    private weak var chevronButton: UIButton?

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)

        let buttons = allDescendantSubviews().compactMap { $0 as? UIButton }
        buttons.forEach {
            $0.addTarget(self, action: #selector(chevronTapped), for: .touchUpInside)
        }
        chevronButton = buttons.first
        applyTheme()
    }

    func configure(withTitle title: String, showsChevron: Bool = true) {
        titleLabel.text = title
        isHidden = title.isEmpty
        chevronButton?.isHidden = title.isEmpty || !showsChevron
    }

    @objc private func chevronTapped() {
        onChevronTapped?()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyTheme()
    }

    private func applyTheme() {
        titleLabel.textColor = WardrobeTheme.title(traitCollection)
        chevronButton?.tintColor = WardrobeTheme.accent(traitCollection)
    }
}

private extension UIView {
    func allDescendantSubviews() -> [UIView] {
        subviews + subviews.flatMap { $0.allDescendantSubviews() }
    }
}
