//
//  StyleActionCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 12/02/26.
//
import UIKit
final class StyleActionCell: UICollectionViewCell {

    static let reuseIdentifier = "StyleActionCell"

    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var iconImageView: UIImageView!

        private let gradientLayer = CAGradientLayer()
        private let shineLayer = CAGradientLayer()
        private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
        private let accentCircleView = UIView()
        private let artworkImageView = UIImageView()

        // MARK: - Lifecycle
        override func awakeFromNib() {
            super.awakeFromNib()

            setupUI()
            setupGradient()
        }

        override func layoutSubviews() {
            super.layoutSubviews()

            // 🔥 Ensure correct layout before applying frame
            cardView.layoutIfNeeded()

            // 🔥 Always update frame
            blurView.frame = cardView.bounds
            gradientLayer.frame = cardView.bounds
            shineLayer.frame = cardView.bounds
        }

        // MARK: - Setup UI
        private func setupUI() {
            cardView.layer.cornerRadius = 18
            cardView.layer.masksToBounds = true
            cardView.layer.shadowColor = UIColor(red: 0.62, green: 0.18, blue: 1, alpha: 0.45).cgColor
            cardView.layer.shadowOpacity = 0.22
            cardView.layer.shadowRadius = 18
            cardView.layer.shadowOffset = CGSize(width: 0, height: 10)

            // 🔥 VERY IMPORTANT
            cardView.backgroundColor = .clear
            artworkImageView.contentMode = .scaleAspectFill
            artworkImageView.clipsToBounds = true
            artworkImageView.alpha = 0.82
            artworkImageView.isUserInteractionEnabled = false
            if artworkImageView.superview == nil {
                cardView.insertSubview(artworkImageView, at: 0)
            }

            blurView.isUserInteractionEnabled = false
            blurView.clipsToBounds = true
            blurView.layer.cornerRadius = 18

            if blurView.superview == nil {
                cardView.insertSubview(blurView, aboveSubview: artworkImageView)
            }

            titleLabel.font = .systemFont(ofSize: 19, weight: .bold)
            titleLabel.textColor = .white
            titleLabel.numberOfLines = 2
            titleLabel.adjustsFontSizeToFitWidth = true
            titleLabel.minimumScaleFactor = 0.78

            subtitleLabel.font = .systemFont(ofSize: 14, weight: .medium)
            subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.70)
            subtitleLabel.numberOfLines = 2

            accentCircleView.backgroundColor = UIColor(red: 0.36, green: 0.13, blue: 0.78, alpha: 0.72)
            accentCircleView.layer.cornerRadius = 20
            accentCircleView.layer.borderWidth = 1
            accentCircleView.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
            accentCircleView.isUserInteractionEnabled = false

            if accentCircleView.superview == nil {
                cardView.insertSubview(accentCircleView, belowSubview: iconImageView)
            }

            artworkImageView.translatesAutoresizingMaskIntoConstraints = false
            accentCircleView.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                artworkImageView.topAnchor.constraint(equalTo: cardView.topAnchor),
                artworkImageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
                artworkImageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
                artworkImageView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),

                accentCircleView.centerXAnchor.constraint(equalTo: iconImageView.centerXAnchor),
                accentCircleView.centerYAnchor.constraint(equalTo: iconImageView.centerYAnchor),
                accentCircleView.widthAnchor.constraint(equalToConstant: 40),
                accentCircleView.heightAnchor.constraint(equalToConstant: 40)
            ])

            cardView.bringSubviewToFront(titleLabel)
            cardView.bringSubviewToFront(subtitleLabel)
            cardView.bringSubviewToFront(accentCircleView)
            cardView.bringSubviewToFront(iconImageView)
        }

        // MARK: - Gradient
        private func setupGradient() {
            gradientLayer.colors = [
                      UIColor(red: 0.41, green: 0.10, blue: 0.72, alpha: 0.58).cgColor,
                      UIColor(red: 0.10, green: 0.08, blue: 0.31, alpha: 0.60).cgColor,
                      UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 0.82).cgColor
                  ]

                  gradientLayer.startPoint = CGPoint(x: 0, y: 0)
                  gradientLayer.endPoint = CGPoint(x: 1, y: 1)
            
            // 🔥 Prevent duplicate layers
            if gradientLayer.superlayer == nil {
                cardView.layer.insertSublayer(gradientLayer, above: blurView.layer)
            }

            shineLayer.colors = [
                UIColor.white.withAlphaComponent(0.22).cgColor,
                UIColor.clear.cgColor,
                UIColor(red: 0.67, green: 0.21, blue: 1, alpha: 0.22).cgColor
            ]
            shineLayer.locations = [0, 0.42, 1]
            shineLayer.startPoint = CGPoint(x: 0, y: 0)
            shineLayer.endPoint = CGPoint(x: 1, y: 1)

            if shineLayer.superlayer == nil {
                cardView.layer.insertSublayer(shineLayer, above: gradientLayer)
            }

            cardView.layer.borderWidth = 1.2
            cardView.layer.borderColor = UIColor(red: 0.72, green: 0.31, blue: 1, alpha: 0.52).cgColor
        }

        // MARK: - Configure
        func configure(title: String, subtitle: String, icon: String, artworkName: String? = nil) {
            titleLabel.text = title
            subtitleLabel.text = subtitle
            iconImageView.image = UIImage(systemName: icon)
            iconImageView.tintColor = .white
            artworkImageView.image = artworkName.flatMap { UIImage(named: $0) }
        }
    }
