//
//  PrimaryButtonCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 19/03/26.
//
import UIKit

final class PrimaryButtonCell: UICollectionViewCell {

    @IBOutlet weak var button: UIButton!
  
        // MARK: - Actions
        var onTap: (() -> Void)?

        // MARK: - Types
        enum ButtonStyle {
            case primary
            case secondary
            case disabled
        }

        // MARK: - State
        private var style: ButtonStyle = .primary
        private var gradientLayer: CAGradientLayer?

        // MARK: - Lifecycle

        override func awakeFromNib() {
            super.awakeFromNib()
            setup()
        }

        override func prepareForReuse() {
            super.prepareForReuse()

            // Reset everything cleanly
            style = .primary
            removeGradient()
            button.setTitle(nil, for: .normal)
            button.backgroundColor = .clear
            button.layer.borderWidth = 0
            button.isUserInteractionEnabled = true
        }

        override func layoutSubviews() {
            super.layoutSubviews()

            // Ensure correct layout
            contentView.frame = bounds

            button.layer.cornerRadius = 18

            // Handle gradient ONLY here
            switch style {
            case .primary:
                addGradient()
                button.backgroundColor = .clear
                button.layer.borderWidth = 0
                button.isUserInteractionEnabled = true

            case .secondary:
                removeGradient()
                button.backgroundColor = UIColor(white: 0.38, alpha: 1)
                button.layer.borderWidth = 0
                button.isUserInteractionEnabled = true

            case .disabled:
                removeGradient()
                button.backgroundColor = UIColor(white: 0.28, alpha: 1)
                button.layer.borderWidth = 0
                button.isUserInteractionEnabled = false
            }

            // Always sync gradient frame
            gradientLayer?.frame = button.bounds
            gradientLayer?.cornerRadius = button.layer.cornerRadius
        }

        // MARK: - Setup

        private func setup() {
            button.clipsToBounds = true
            button.configuration = nil
            button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            button.layer.masksToBounds = true

            button.addAction(UIAction { [weak self] _ in
                self?.onTap?()
            }, for: .touchUpInside)
        }

        // MARK: - Configure

        func configure(title: String, style: ButtonStyle) {
            self.style = style
            button.setTitle(title, for: .normal)

            switch style {
            case .primary:
                button.setTitleColor(.white, for: .normal)

            case .secondary:
                button.setTitleColor(.white, for: .normal)

            case .disabled:
                button.setTitleColor(UIColor.white.withAlphaComponent(0.62), for: .normal)
            }

            // Trigger layout update
            setNeedsLayout()
        }

        // MARK: - Gradient

        private func addGradient() {
            // Safety: remove existing first (prevents stacking)
            removeGradient()

            let gradient = CAGradientLayer()
            gradient.colors = [
                UIColor.systemPurple.cgColor,
                UIColor.systemIndigo.cgColor
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0.5)
            gradient.endPoint = CGPoint(x: 1, y: 0.5)

            button.layer.insertSublayer(gradient, at: 0)
            gradientLayer = gradient
        }

        private func removeGradient() {
            gradientLayer?.removeFromSuperlayer()
            gradientLayer = nil
        }
    }
