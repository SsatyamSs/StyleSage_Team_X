//
//  PlanHeaderCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 19/03/26.
//
import UIKit

final class PlanHeaderCell: UICollectionViewCell {

    // 🔥 THIS FIXES YOUR ERROR
    var onBackTap: (() -> Void)?

    private let titleLabel = UILabel()
    private let dateLabel = UILabel()
    private let backButton = UIButton()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {

        // Back button
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor(white: 0.15, alpha: 1)
        backButton.layer.cornerRadius = 22

        backButton.addAction(UIAction { [weak self] _ in
            self?.onBackTap?()
        }, for: .touchUpInside)

        // Title
        titleLabel.text = "Plan Outfit"
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 20, weight: .semibold)

        // Date
        dateLabel.textColor = UIColor(white: 0.7, alpha: 1)
        dateLabel.font = .systemFont(ofSize: 14)

        let stack = UIStackView(arrangedSubviews: [titleLabel, dateLabel])
        stack.axis = .vertical
        stack.alignment = .center

        contentView.addSubview(backButton)
        contentView.addSubview(stack)

        backButton.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            backButton.topAnchor.constraint(equalTo: contentView.topAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 44),
            backButton.heightAnchor.constraint(equalToConstant: 44),

            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    func configure(date: Date?) {
        if let date {
            let f = DateFormatter()
            f.dateFormat = "EEE, MMM d"
            dateLabel.text = f.string(from: date)
        }
    }
}
