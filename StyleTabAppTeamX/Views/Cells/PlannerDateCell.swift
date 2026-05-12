//
//  PlannerDateCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 09/02/26.
//

import UIKit

final class PlannerDateCell: UICollectionViewCell {

    static let reuseIdentifier = "PlannerDateCell"
    private let selectedGradient = CAGradientLayer()
    private let dayLabel = UILabel()
    private let dateLabel = UILabel()
    private let dotView = UIView()
    
    
    override func layoutSubviews() {
        super.layoutSubviews()

        selectedGradient.frame = contentView.bounds
        selectedGradient.cornerRadius = contentView.layer.cornerRadius
    }
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.layer.cornerRadius = 14
        contentView.layer.masksToBounds = true

        // 🔥 subtle base (not full black)
        contentView.backgroundColor = UIColor(red: 0.04, green: 0.04, blue: 0.10, alpha: 1)

        // 🔥 border (this is the key)
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor

        dayLabel.font = .systemFont(ofSize: 12, weight: .medium)
        dayLabel.textAlignment = .center

        dateLabel.font = .systemFont(ofSize: 19, weight: .bold)
        dateLabel.textAlignment = .center

        dotView.backgroundColor = .systemPurple
        dotView.layer.cornerRadius = 3
        dotView.isHidden = true

        contentView.addSubview(dayLabel)
        contentView.addSubview(dateLabel)
        contentView.addSubview(dotView)

        dayLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dotView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            dayLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            dayLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            dateLabel.topAnchor.constraint(equalTo: dayLabel.bottomAnchor, constant: 5),
            dateLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),

            dotView.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 6),
            dotView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            dotView.widthAnchor.constraint(equalToConstant: 6),
            dotView.heightAnchor.constraint(equalToConstant: 6)
        ])
    }

    func configure(day: String, date: String, selected: Bool, hasEvent: Bool) {
        dayLabel.text = day
        dateLabel.text = date
        dotView.isHidden = !hasEvent

        if selected {

            contentView.backgroundColor = .clear   // 🔥 MUST BE CLEAR

            selectedGradient.colors = [
                UIColor(red: 0.86, green: 0.28, blue: 1, alpha: 1).cgColor,
                UIColor(red: 0.31, green: 0.16, blue: 0.78, alpha: 1).cgColor,
                UIColor(red: 0.05, green: 0.02, blue: 0.13, alpha: 1).cgColor
            ]

            selectedGradient.startPoint = CGPoint(x: 0, y: 0)
            selectedGradient.endPoint = CGPoint(x: 1, y: 1)

            // remove border for selected
            contentView.layer.borderWidth = 1.2
            contentView.layer.borderColor = UIColor(red: 0.95, green: 0.54, blue: 1, alpha: 0.9).cgColor

            // insert if not already
            if selectedGradient.superlayer == nil {
                contentView.layer.insertSublayer(selectedGradient, at: 0)
            }

            dayLabel.textColor = .white
            dateLabel.textColor = .white

        } else {

            // 🔥 REMOVE gradient when not selected
            selectedGradient.removeFromSuperlayer()

            contentView.backgroundColor = UIColor(red: 0.04, green: 0.04, blue: 0.10, alpha: 1)

            contentView.layer.borderWidth = 1
            contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor

            dayLabel.textColor = UIColor.white.withAlphaComponent(0.62)
            dateLabel.textColor = .white
        }
    }
}
