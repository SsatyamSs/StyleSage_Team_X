import Foundation
import UIKit
import FirebaseAuth
final class GreetingHeaderView: UICollectionReusableView {

    static let reuseIdentifier = "GreetingHeaderView"

    private let backgroundView = UIView()
    private let heroImageView = UIImageView(image: UIImage(named: "style_hero_closet"))
    private let heroScrimLayer = CAGradientLayer()
    private let glowLayer = CAGradientLayer()
    private let avatarContainerView = UIView()
    private let avatarGlowLayer = CAGradientLayer()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let profileImageView = UIImageView()

    // 🔥 Callback
    var onProfileTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .clear
        clipsToBounds = false

        backgroundView.backgroundColor = UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1)
        backgroundView.layer.cornerRadius = 24
        backgroundView.layer.masksToBounds = true

        heroImageView.contentMode = .scaleAspectFill
        heroImageView.alpha = 0.78
        heroImageView.clipsToBounds = true

        heroScrimLayer.colors = [
            UIColor.black.withAlphaComponent(0.62).cgColor,
            UIColor(red: 0.06, green: 0.02, blue: 0.16, alpha: 0.26).cgColor,
            UIColor.black.withAlphaComponent(0.72).cgColor
        ]
        heroScrimLayer.locations = [0, 0.45, 1]
        heroScrimLayer.startPoint = CGPoint(x: 0, y: 0.5)
        heroScrimLayer.endPoint = CGPoint(x: 1, y: 0.5)

        glowLayer.colors = [
            UIColor(red: 0.47, green: 0.12, blue: 0.95, alpha: 0.82).cgColor,
            UIColor(red: 0.06, green: 0.05, blue: 0.16, alpha: 0.58).cgColor,
            UIColor(red: 0.01, green: 0.01, blue: 0.04, alpha: 1).cgColor
        ]
        glowLayer.locations = [0, 0.48, 1]
        glowLayer.startPoint = CGPoint(x: 1, y: 0)
        glowLayer.endPoint = CGPoint(x: 0, y: 1)

        avatarContainerView.layer.cornerRadius = 25
        avatarContainerView.layer.masksToBounds = true
        avatarContainerView.backgroundColor = UIColor(red: 0.12, green: 0.08, blue: 0.24, alpha: 1)

        avatarGlowLayer.colors = [
            UIColor(red: 0.92, green: 0.22, blue: 1, alpha: 1).cgColor,
            UIColor(red: 0.35, green: 0.24, blue: 1, alpha: 1).cgColor
        ]
        avatarGlowLayer.startPoint = CGPoint(x: 0, y: 0)
        avatarGlowLayer.endPoint = CGPoint(x: 1, y: 1)

        titleLabel.text = "Style"
        titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.82

        subtitleLabel.text = "Your personal style hub"
        subtitleLabel.font = .systemFont(ofSize: 17, weight: .medium)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.78)
        subtitleLabel.numberOfLines = 1

        profileImageView.image = UIImage(systemName: "person.circle.fill")
        profileImageView.tintColor = UIColor(red: 0.82, green: 0.66, blue: 1, alpha: 1)
        profileImageView.backgroundColor = UIColor(red: 0.09, green: 0.07, blue: 0.18, alpha: 1)
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.cornerRadius = 22
        profileImageView.clipsToBounds = true
        refreshProfileImage()

        // 🔥 Enable tap
        avatarContainerView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(profileTapped))
        avatarContainerView.addGestureRecognizer(tapGesture)

        addSubview(backgroundView)
        backgroundView.addSubview(heroImageView)
        backgroundView.layer.insertSublayer(heroScrimLayer, above: heroImageView.layer)
        backgroundView.layer.insertSublayer(glowLayer, at: 0)
        backgroundView.addSubview(avatarContainerView)
        avatarContainerView.layer.insertSublayer(avatarGlowLayer, at: 0)
        avatarContainerView.addSubview(profileImageView)
        addSubview(titleLabel)
        addSubview(subtitleLabel)

        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        heroImageView.translatesAutoresizingMaskIntoConstraints = false
        avatarContainerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        profileImageView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),

            heroImageView.topAnchor.constraint(equalTo: backgroundView.topAnchor),
            heroImageView.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor),
            heroImageView.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor),
            heroImageView.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor),

            avatarContainerView.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -16),
            avatarContainerView.topAnchor.constraint(equalTo: backgroundView.topAnchor, constant: 16),
            avatarContainerView.widthAnchor.constraint(equalToConstant: 50),
            avatarContainerView.heightAnchor.constraint(equalToConstant: 50),

            profileImageView.centerXAnchor.constraint(equalTo: avatarContainerView.centerXAnchor),
            profileImageView.centerYAnchor.constraint(equalTo: avatarContainerView.centerYAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 44),
            profileImageView.heightAnchor.constraint(equalToConstant: 44),

            titleLabel.leadingAnchor.constraint(equalTo: backgroundView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: avatarContainerView.leadingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: subtitleLabel.topAnchor, constant: -8),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: backgroundView.trailingAnchor, constant: -82),
            subtitleLabel.bottomAnchor.constraint(equalTo: backgroundView.bottomAnchor, constant: -24)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        glowLayer.frame = backgroundView.bounds
        heroScrimLayer.frame = backgroundView.bounds
        avatarGlowLayer.frame = avatarContainerView.bounds
    }

    func refreshProfileImage() {
        if let image = UserImageManager.shared.loadImage() {
            profileImageView.image = image
            profileImageView.tintColor = nil
        } else {
            profileImageView.image = UIImage(systemName: "person.crop.circle.fill")
            profileImageView.tintColor = UIColor(red: 0.82, green: 0.66, blue: 1, alpha: 1)
        }
    }

    // 🔥 Tap action
    @objc private func profileTapped() {
        onProfileTapped?()
    }
}
