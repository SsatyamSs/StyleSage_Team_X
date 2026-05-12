import UIKit

class OutfitItemCell: UICollectionViewCell {

    enum DisplayStyle {
        case featured
        case compact
    }

    @IBOutlet weak var mainImageView: UIImageView!
    @IBOutlet weak var heartButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    private var itemID: UUID?
    private var imageHeightConstraint: NSLayoutConstraint?
    private var imageTopConstraint: NSLayoutConstraint?
    private var imageLeadingConstraint: NSLayoutConstraint?
    private var imageTrailingConstraint: NSLayoutConstraint?
    private var titleTopConstraint: NSLayoutConstraint?
    private var subtitleTopConstraint: NSLayoutConstraint?
    private var subtitleBottomConstraint: NSLayoutConstraint?
    private var currentStyle: DisplayStyle = .featured
    private var shouldShowHeart = false
    private var suppressCardGlow = false
    private let statusBadgeLabel = StatusBadgeLabel()
    private let favoriteFlashView = UIImageView(image: UIImage(systemName: "heart.fill"))
    private let surfaceView = UIView()
    private let textTintView = UIView()
    private let borderOverlayView = UIView()
    var onDoubleTapFavourite: (() -> Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        clipsToBounds = false
        contentView.clipsToBounds = true
        contentView.layer.cornerRadius = 20
        contentView.layer.cornerCurve = .continuous

        imageHeightConstraint = mainImageView.constraints.first(where: { $0.firstAttribute == .height })
        imageTopConstraint = constraints.first {
            $0.firstItem === mainImageView && $0.firstAttribute == .top
        }
        imageLeadingConstraint = constraints.first {
            $0.firstItem === mainImageView && $0.firstAttribute == .leading
        }
        imageTrailingConstraint = constraints.first {
            $0.firstAttribute == .trailing && $0.secondItem === mainImageView
        }
        titleTopConstraint = constraints.first {
            $0.firstItem === titleLabel && $0.firstAttribute == .top && $0.secondItem === mainImageView
        }
        subtitleTopConstraint = constraints.first {
            $0.firstItem === subtitleLabel && $0.firstAttribute == .top && $0.secondItem === titleLabel
        }
        subtitleBottomConstraint = constraints.first {
            $0.firstAttribute == .bottom && $0.secondItem === subtitleLabel && $0.secondAttribute == .bottom
        }

        setupImage()
        setupSurface()
        setupHeart()
        setupStatusBadge()
        setupFavoriteFlash()

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap))
        doubleTap.numberOfTapsRequired = 2
        contentView.addGestureRecognizer(doubleTap)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        contentView.layer.cornerRadius = surfaceView.layer.cornerRadius
        heartButton.layer.cornerRadius = heartButton.bounds.height / 2
        statusBadgeLabel.layer.cornerRadius = statusBadgeLabel.bounds.height / 2
        applyTheme()
        clearGlowOverlay()
        contentView.sendSubviewToBack(surfaceView)
        contentView.bringSubviewToFront(titleLabel)
        contentView.bringSubviewToFront(subtitleLabel)
        contentView.bringSubviewToFront(heartButton)
        contentView.bringSubviewToFront(statusBadgeLabel)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        itemID = nil
        shouldShowHeart = false
        mainImageView.image = nil
        titleLabel.text = nil
        subtitleLabel.text = nil
        statusBadgeLabel.text = nil
        statusBadgeLabel.isHidden = true
        titleLabel.isHidden = false
        subtitleLabel.isHidden = false
        heartButton.isHidden = true
        favoriteFlashView.alpha = 0
        onDoubleTapFavourite = nil
        suppressCardGlow = false
    }

    func configure(with item: ClothingItem,
                   style: DisplayStyle = .featured,
                   showHeart: Bool,
                   suppressCardGlow: Bool = false) {
        itemID = item.id
        currentStyle = style
        shouldShowHeart = showHeart
        self.suppressCardGlow = suppressCardGlow

        titleLabel.text = item.name
        subtitleLabel.text = subtitleText(for: item)
        applyStyle(style)

        if let image = ImageStorage.loadWardrobeImage(named: item.imageName) {
            mainImageView.image = image
        } else {
            mainImageView.image = UIImage(named: "demo_outfit")
            print("❌ Image NOT found:", item.imageName)
        }

        updateHeartAppearance(isFavourite: item.isFavourite)
        configureStatusBadge(with: item.status)
    }

    private func subtitleText(for item: ClothingItem) -> String {
        let leading = item.occasion.isEmpty ? item.subCategory : item.occasion

        if item.category == .outfit {
            return leading.isEmpty ? "AI" : "\(leading) · AI"
        }

        if item.brand.isEmpty {
            return leading.isEmpty ? item.subCategory : leading
        }

        return leading.isEmpty ? item.brand : "\(leading) · \(item.brand)"
    }

    private func applyStyle(_ style: DisplayStyle) {
        let isDark = WardrobeTheme.isDark(traitCollection)
        switch style {
        case .featured:
            imageHeightConstraint?.constant = 220
            imageTopConstraint?.constant = 10
            imageLeadingConstraint?.constant = 10
            imageTrailingConstraint?.constant = 10
            titleTopConstraint?.constant = 10
            subtitleTopConstraint?.constant = 5
            subtitleBottomConstraint?.constant = 12
            mainImageView.layer.cornerRadius = 14
            titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)
            subtitleLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
            titleLabel.textColor = WardrobeTheme.title(traitCollection)
            subtitleLabel.textColor = WardrobeTheme.subtitle(traitCollection)
            titleLabel.numberOfLines = 1
            subtitleLabel.numberOfLines = 1
            subtitleLabel.isHidden = false

        case .compact:
            imageHeightConstraint?.constant = 126
            imageTopConstraint?.constant = 9
            imageLeadingConstraint?.constant = 9
            imageTrailingConstraint?.constant = 9
            titleTopConstraint?.constant = 8
            subtitleTopConstraint?.constant = 4
            subtitleBottomConstraint?.constant = 8
            mainImageView.layer.cornerRadius = 13
            titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
            subtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
            titleLabel.textColor = WardrobeTheme.title(traitCollection)
            subtitleLabel.textColor = WardrobeTheme.subtitle(traitCollection)
            titleLabel.numberOfLines = 2
            subtitleLabel.numberOfLines = 1
            subtitleLabel.isHidden = true
        }

        titleLabel.lineBreakMode = .byWordWrapping
        subtitleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.adjustsFontForContentSizeCategory = false
        subtitleLabel.adjustsFontForContentSizeCategory = false
    }

    private func setupImage() {
        mainImageView.layer.cornerRadius = 20
        mainImageView.clipsToBounds = true
        mainImageView.contentMode = .scaleAspectFit
        mainImageView.backgroundColor = WardrobeTheme.secondaryBackground(traitCollection).withAlphaComponent(0.96)
    }

    private func setupSurface() {
        guard surfaceView.superview == nil else { return }
        surfaceView.translatesAutoresizingMaskIntoConstraints = false
        surfaceView.layer.cornerRadius = 20
        surfaceView.layer.cornerCurve = .continuous
        surfaceView.layer.masksToBounds = false
        surfaceView.backgroundColor = WardrobeTheme.card(traitCollection)
        contentView.insertSubview(surfaceView, at: 0)

        textTintView.translatesAutoresizingMaskIntoConstraints = false
        textTintView.isUserInteractionEnabled = false
        textTintView.backgroundColor = UIColor(hex: 0x3A1372, alpha: 0.72)
        contentView.insertSubview(textTintView, aboveSubview: surfaceView)

        borderOverlayView.translatesAutoresizingMaskIntoConstraints = false
        borderOverlayView.isUserInteractionEnabled = false
        borderOverlayView.backgroundColor = .clear
        borderOverlayView.layer.cornerRadius = 20
        borderOverlayView.layer.cornerCurve = .continuous
        borderOverlayView.layer.borderWidth = 0
        borderOverlayView.layer.borderColor = UIColor.clear.cgColor
        contentView.addSubview(borderOverlayView)

        NSLayoutConstraint.activate([
            surfaceView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            surfaceView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            surfaceView.topAnchor.constraint(equalTo: contentView.topAnchor),
            surfaceView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            textTintView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            textTintView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            textTintView.topAnchor.constraint(equalTo: mainImageView.bottomAnchor, constant: -2),
            textTintView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            borderOverlayView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            borderOverlayView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            borderOverlayView.topAnchor.constraint(equalTo: contentView.topAnchor),
            borderOverlayView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    private func setupHeart() {
        heartButton.setImage(UIImage(systemName: "heart"), for: .normal)
        heartButton.tintColor = WardrobeTheme.accent(traitCollection)
        heartButton.layer.cornerRadius = heartButton.bounds.height / 2
        heartButton.layer.borderWidth = 0
        heartButton.clipsToBounds = true
        heartButton.addTarget(self, action: #selector(heartTapped), for: .touchUpInside)
        contentView.bringSubviewToFront(heartButton)
    }

    private func setupStatusBadge() {
        statusBadgeLabel.translatesAutoresizingMaskIntoConstraints = false
        statusBadgeLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        statusBadgeLabel.textColor = .white
        statusBadgeLabel.textAlignment = .center
        statusBadgeLabel.layer.cornerRadius = 8
        statusBadgeLabel.layer.masksToBounds = true
        statusBadgeLabel.layer.borderWidth = 1
        statusBadgeLabel.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        statusBadgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusBadgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        contentView.addSubview(statusBadgeLabel)

        NSLayoutConstraint.activate([
            statusBadgeLabel.trailingAnchor.constraint(equalTo: mainImageView.trailingAnchor, constant: -8),
            statusBadgeLabel.bottomAnchor.constraint(equalTo: mainImageView.bottomAnchor, constant: -8),
            statusBadgeLabel.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    private func configureStatusBadge(with status: String) {
        let cleanStatus = status.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanStatus.isEmpty, cleanStatus.lowercased() != "available" else {
            statusBadgeLabel.isHidden = true
            return
        }

        statusBadgeLabel.isHidden = false
        statusBadgeLabel.text = shortStatus(cleanStatus)
        statusBadgeLabel.backgroundColor = statusColor(cleanStatus)
    }

    private func shortStatus(_ status: String) -> String {
        switch status.lowercased() {
        case "needs repair": return "Repair"
        case "in laundry": return "Laundry"
        case "lent out": return "Lent"
        default: return status
        }
    }

    private func statusColor(_ status: String) -> UIColor {
        switch status.lowercased() {
        case "needs repair", "in laundry", "lent out", "borrowed":
            return WardrobeTheme.destructive(traitCollection)
        default:
            return WardrobeTheme.destructive(traitCollection)
        }
    }

    private func updateHeartAppearance(isFavourite: Bool) {
        heartButton.isHidden = !shouldShowHeart
        heartButton.setImage(UIImage(systemName: isFavourite ? "heart.fill" : "heart"), for: .normal)
        heartButton.tintColor = isFavourite
            ? WardrobeTheme.accent(traitCollection)
            : WardrobeTheme.subtitle(traitCollection)
        contentView.bringSubviewToFront(heartButton)
    }

    @objc private func heartTapped() {
        guard let id = itemID else { return }

        WardrobeStore.shared.toggleFavourite(id: id)
        updateHeartUI()

        UIView.animate(withDuration: 0.18) {
            self.heartButton.transform = CGAffineTransform(scaleX: 1.12, y: 1.12)
        } completion: { _ in
            UIView.animate(withDuration: 0.18) {
                self.heartButton.transform = .identity
            }
        }
    }

    private func updateHeartUI() {
        guard let id = itemID,
              let item = WardrobeStore.shared.getItem(by: id) else { return }

        updateHeartAppearance(isFavourite: item.isFavourite)
    }

    @objc private func handleDoubleTap() {
        guard shouldShowHeart else { return }
        guard let id = itemID else { return }

        WardrobeStore.shared.toggleFavourite(id: id)
        shouldShowHeart = true
        updateHeartUI()
        animateFavoriteFlash()
        onDoubleTapFavourite?()

        UIView.animate(withDuration: 0.18, animations: {
            self.mainImageView.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            UIView.animate(withDuration: 0.18) {
                self.mainImageView.transform = .identity
            }
        }
    }

    private func setupFavoriteFlash() {
        favoriteFlashView.translatesAutoresizingMaskIntoConstraints = false
        favoriteFlashView.tintColor = WardrobeTheme.accent(traitCollection)
        favoriteFlashView.alpha = 0
        contentView.addSubview(favoriteFlashView)

        NSLayoutConstraint.activate([
            favoriteFlashView.centerXAnchor.constraint(equalTo: mainImageView.centerXAnchor),
            favoriteFlashView.centerYAnchor.constraint(equalTo: mainImageView.centerYAnchor),
            favoriteFlashView.widthAnchor.constraint(equalToConstant: 38),
            favoriteFlashView.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    private func applyTheme() {
        applyWardrobeCardGradient(surfaceView, cornerRadius: 20)
        surfaceView.layer.borderWidth = 0
        surfaceView.layer.borderColor = UIColor.clear.cgColor
        contentView.layer.cornerRadius = surfaceView.layer.cornerRadius
        textTintView.backgroundColor = UIColor(hex: 0x3A1372, alpha: currentStyle == .featured ? 0.64 : 0.76)
        borderOverlayView.layer.cornerRadius = surfaceView.layer.cornerRadius
        borderOverlayView.layer.borderWidth = 0
        borderOverlayView.layer.borderColor = UIColor.clear.cgColor
        mainImageView.backgroundColor = WardrobeTheme.secondaryBackground(traitCollection).withAlphaComponent(0.96)
        heartButton.backgroundColor = WardrobeTheme.controlFill(traitCollection)
        heartButton.layer.borderWidth = 1
        heartButton.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.30).cgColor
        heartButton.layer.shadowColor = WardrobeTheme.shadow(traitCollection).cgColor
        heartButton.layer.shadowOpacity = 0.28
        heartButton.layer.shadowRadius = 10
        heartButton.layer.shadowOffset = CGSize(width: 0, height: 6)
        statusBadgeLabel.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.35).cgColor
    }

    private func applyStaticPurpleBorder() {
        clearGlowOverlay()
        borderOverlayView.layer.cornerRadius = surfaceView.layer.cornerRadius
        borderOverlayView.layer.borderWidth = 0
        borderOverlayView.layer.borderColor = UIColor.clear.cgColor
    }

    private func clearGlowOverlay() {
        borderOverlayView.layer.sublayers?
            .filter { $0.name == "wardrobePurpleGlowGradient" || $0.name == "wardrobeStaticPurpleBorder" }
            .forEach { $0.removeFromSuperlayer() }
        borderOverlayView.backgroundColor = .clear
        borderOverlayView.layer.shadowOpacity = 0
        borderOverlayView.layer.borderWidth = 0
        borderOverlayView.layer.borderColor = UIColor.clear.cgColor
    }

    private func animateFavoriteFlash() {
        favoriteFlashView.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
        UIView.animate(withDuration: 0.18, animations: {
            self.favoriteFlashView.alpha = 1
            self.favoriteFlashView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.22, delay: 0.15) {
                self.favoriteFlashView.alpha = 0
                self.favoriteFlashView.transform = .identity
            }
        }
    }
}

private final class StatusBadgeLabel: UILabel {
    private let insets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right,
                      height: size.height + insets.top + insets.bottom)
    }
}
