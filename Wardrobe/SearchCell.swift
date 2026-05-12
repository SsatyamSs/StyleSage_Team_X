import UIKit

class SearchCell: UICollectionViewCell, UISearchBarDelegate {

    @IBOutlet weak var FilterButton: UIButton!
    @IBOutlet weak var HeartButton: UIButton!
    @IBOutlet weak var SearchBar: UISearchBar!

    weak var homeVC: HomeCollectionViewController?
     
        private let titleLabel = UILabel()
        private let plusButton = UIButton(type: .system)
        private let statsButton = UIButton(type: .system)
        private var didRebuildLayout = false
        private var isApplyingText = false
        private let searchGlassTag = 4401
        private let heroCard = UIView()
        private let heroImageView = UIImageView()
        private let heroOverlayView = UIView()
        private let heroGreetingLabel = UILabel()
        private let heroTitleLabel = UILabel()
        private let heroAvatarView = UIImageView()
        private var heroHeightConstraint: NSLayoutConstraint?
        private var didInstallCircleConstraints = false
     
        override func awakeFromNib() {
            super.awakeFromNib()
            backgroundColor = .clear
            contentView.backgroundColor = .clear
     
            SearchBar.delegate = self
            SearchBar.showsCancelButton = false
            SearchBar.searchTextField.clearButtonMode = .never
     
            rebuildLayoutIfNeeded()
            styleSearchBar()
            refreshFavouriteIcon()
        }
     
        override func layoutSubviews() {
            super.layoutSubviews()
            applyTheme()
            styleSearchBar()
            styleCircleButton(button: HeartButton, iconName: "heart", symbolPointSize: 18)
            styleCircleButton(button: FilterButton, iconName: "slider.horizontal.3", symbolPointSize: 18)
            styleCircleButton(button: statsButton, iconName: "chart.bar.xaxis", filled: false)
            styleCircleButton(button: plusButton, iconName: "plus", filled: true)
            enforceCircleButtons()
        }
     
        override func prepareForReuse() {
            super.prepareForReuse()
            isApplyingText = true
            SearchBar.text = nil
            isApplyingText = false
            refreshFavouriteIcon()
        }
     
        func configure(with text: String) {
            isApplyingText = true
            SearchBar.text = text
            isApplyingText = false
            refreshFavouriteIcon()
        }
     
        func focusSearchBar(cursorOffset: Int? = nil) {
            SearchBar.becomeFirstResponder()
            SearchBar.searchTextField.becomeFirstResponder()
            guard let cursorOffset else { return }
            let position = SearchBar.searchTextField.position(
                from: SearchBar.searchTextField.beginningOfDocument,
                offset: min(cursorOffset, SearchBar.text?.count ?? cursorOffset)
            )
            if let position {
                SearchBar.searchTextField.selectedTextRange = SearchBar.searchTextField.textRange(from: position, to: position)
            }
        }
     
        func cursorOffset() -> Int? {
            guard let range = SearchBar.searchTextField.selectedTextRange else { return nil }
            return SearchBar.searchTextField.offset(from: SearchBar.searchTextField.beginningOfDocument, to: range.start)
        }
     
        private func rebuildLayoutIfNeeded() {
            guard !didRebuildLayout else { return }
            didRebuildLayout = true
     
            let container = contentView.subviews.first ?? contentView
            container.backgroundColor = .clear
     
            SearchBar.removeFromSuperview()
            HeartButton.removeFromSuperview()
            FilterButton.removeFromSuperview()
     
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            titleLabel.text = "Wardrobe"
            titleLabel.textColor = WardrobeTheme.title(traitCollection)
            titleLabel.font = .systemFont(ofSize: 34, weight: .bold)
            titleLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
            titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
     
            statsButton.translatesAutoresizingMaskIntoConstraints = false
            statsButton.addTarget(self, action: #selector(statsTapped), for: .touchUpInside)
     
            plusButton.translatesAutoresizingMaskIntoConstraints = false
            plusButton.addTarget(self, action: #selector(plusTapped), for: .touchUpInside)
     
            SearchBar.translatesAutoresizingMaskIntoConstraints = false
            HeartButton.translatesAutoresizingMaskIntoConstraints = false
            FilterButton.translatesAutoresizingMaskIntoConstraints = false
     
            let actionSpacer = UIView()
            actionSpacer.translatesAutoresizingMaskIntoConstraints = false

            let topActionsRow = UIStackView(arrangedSubviews: [actionSpacer, statsButton, plusButton])
            topActionsRow.translatesAutoresizingMaskIntoConstraints = false
            topActionsRow.alignment = .center
            topActionsRow.spacing = 10
     
            buildHeroCardIfNeeded()
     
            let searchRow = UIStackView(arrangedSubviews: [SearchBar, HeartButton, FilterButton])
            searchRow.translatesAutoresizingMaskIntoConstraints = false
            searchRow.alignment = .center
            searchRow.spacing = 8
            searchRow.distribution = .fill
     
            SearchBar.setContentHuggingPriority(.defaultLow, for: .horizontal)
            SearchBar.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            HeartButton.setContentHuggingPriority(.required, for: .horizontal)
            FilterButton.setContentHuggingPriority(.required, for: .horizontal)
     
            container.addSubview(heroCard)
            heroCard.addSubview(topActionsRow)
            heroCard.addSubview(titleLabel)
            heroCard.addSubview(searchRow)
     
            heroHeightConstraint = heroCard.heightAnchor.constraint(equalToConstant: 166)
     
            NSLayoutConstraint.activate([
                heroCard.topAnchor.constraint(equalTo: container.topAnchor, constant: 0),
                heroCard.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                heroCard.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                heroHeightConstraint!,
     
                topActionsRow.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 22),
                topActionsRow.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: 18),
                topActionsRow.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor, constant: -18),

                titleLabel.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 48),
                titleLabel.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor),
                titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: statsButton.leadingAnchor, constant: -16),
     
                statsButton.widthAnchor.constraint(equalToConstant: 50),
                statsButton.heightAnchor.constraint(equalToConstant: 50),
                plusButton.widthAnchor.constraint(equalToConstant: 50),
                plusButton.heightAnchor.constraint(equalToConstant: 50),
     
                searchRow.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: -6),
                searchRow.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor, constant: -8),
                searchRow.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
                searchRow.bottomAnchor.constraint(lessThanOrEqualTo: heroCard.bottomAnchor, constant: -12),
     
                SearchBar.heightAnchor.constraint(equalToConstant: 50),
     
                HeartButton.widthAnchor.constraint(equalToConstant: 50),
                HeartButton.heightAnchor.constraint(equalToConstant: 50),
                FilterButton.widthAnchor.constraint(equalToConstant: 50),
                FilterButton.heightAnchor.constraint(equalToConstant: 50),
                container.bottomAnchor.constraint(equalTo: heroCard.bottomAnchor)
            ])
        }
     
        private func buildHeroCardIfNeeded() {
            guard heroCard.superview == nil else { return }
     
            heroCard.translatesAutoresizingMaskIntoConstraints = false
            heroCard.layer.cornerRadius = 0
            heroCard.layer.cornerCurve = .continuous
            heroCard.clipsToBounds = true
     
            heroImageView.translatesAutoresizingMaskIntoConstraints = false
            heroImageView.contentMode = .scaleAspectFill
            heroImageView.image = nil
            heroImageView.alpha = 0
            heroCard.addSubview(heroImageView)
     
            heroOverlayView.translatesAutoresizingMaskIntoConstraints = false
            heroCard.addSubview(heroOverlayView)
     
            heroGreetingLabel.translatesAutoresizingMaskIntoConstraints = false
            heroGreetingLabel.text = ""
            heroGreetingLabel.font = .systemFont(ofSize: 14, weight: .semibold)
            heroGreetingLabel.textColor = .white
     
            heroTitleLabel.translatesAutoresizingMaskIntoConstraints = false
            heroTitleLabel.text = ""
            heroTitleLabel.numberOfLines = 2
            heroTitleLabel.font = .systemFont(ofSize: 24, weight: .bold)
            heroTitleLabel.textColor = .white
     
            heroAvatarView.translatesAutoresizingMaskIntoConstraints = false
            heroAvatarView.image = UIImage(named: "person_demo")
            heroAvatarView.contentMode = .scaleAspectFill
            heroAvatarView.layer.cornerRadius = 22
            heroAvatarView.clipsToBounds = true
            heroAvatarView.layer.borderWidth = 2
            heroAvatarView.layer.borderColor = UIColor.white.withAlphaComponent(0.24).cgColor
     
            heroCard.addSubview(heroGreetingLabel)
            heroCard.addSubview(heroTitleLabel)
            heroCard.addSubview(heroAvatarView)
     
            NSLayoutConstraint.activate([
                heroImageView.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor),
                heroImageView.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor),
                heroImageView.topAnchor.constraint(equalTo: heroCard.topAnchor),
                heroImageView.bottomAnchor.constraint(equalTo: heroCard.bottomAnchor),
     
                heroOverlayView.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor),
                heroOverlayView.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor),
                heroOverlayView.topAnchor.constraint(equalTo: heroCard.topAnchor),
                heroOverlayView.bottomAnchor.constraint(equalTo: heroCard.bottomAnchor),
     
                heroGreetingLabel.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: 16),
                heroGreetingLabel.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 28),
     
                heroAvatarView.trailingAnchor.constraint(equalTo: heroCard.trailingAnchor, constant: -18),
                heroAvatarView.topAnchor.constraint(equalTo: heroCard.topAnchor, constant: 18),
                heroAvatarView.widthAnchor.constraint(equalToConstant: 44),
                heroAvatarView.heightAnchor.constraint(equalToConstant: 44),
     
                heroTitleLabel.leadingAnchor.constraint(equalTo: heroCard.leadingAnchor, constant: 16),
                heroTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: heroAvatarView.leadingAnchor, constant: -12),
                heroTitleLabel.topAnchor.constraint(equalTo: heroGreetingLabel.bottomAnchor, constant: 10),
                heroTitleLabel.bottomAnchor.constraint(lessThanOrEqualTo: heroCard.bottomAnchor, constant: -26)
            ])
        }
     
        private func styleSearchBar() {
            SearchBar.searchBarStyle = .minimal
            SearchBar.placeholder = "Search"
            SearchBar.barTintColor = .clear
            SearchBar.backgroundImage = UIImage()
     
            let textField = SearchBar.searchTextField
            textField.textColor = WardrobeTheme.title(traitCollection)
            textField.backgroundColor = WardrobeTheme.searchFill(traitCollection)
            textField.layer.cornerRadius = max(12, textField.bounds.height / 2)
            textField.layer.borderWidth = 1
            textField.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.30).cgColor
            textField.layer.shadowOpacity = 0
            textField.layer.shadowRadius = 0
            textField.layer.shadowOffset = .zero
            textField.layer.shadowColor = UIColor.clear.cgColor
            textField.layer.shadowPath = nil
            textField.clipsToBounds = true
            textField.leftView?.tintColor = WardrobeTheme.accent(traitCollection)
            textField.attributedPlaceholder = NSAttributedString(
                string: "Search",
                attributes: [.foregroundColor: WardrobeTheme.subtitle(traitCollection)]
            )
            removeGlassBackground(from: textField)
        }
     
        private func styleCircleButton(
            button: UIButton,
            iconName: String,
            filled: Bool = false,
            symbolPointSize: CGFloat = 24
        ) {
            button.layoutIfNeeded()
            let side = min(button.bounds.width, button.bounds.height)
            let radius = max(0, side / 2)
     
            button.layer.cornerRadius = radius
            button.layer.cornerCurve = .continuous
            button.clipsToBounds = true
            button.layer.masksToBounds = true
     
            button.layer.borderWidth = 1
            button.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.48).cgColor
     
            button.layer.shadowOpacity = 0
            button.layer.shadowRadius = 0
            button.layer.shadowOffset = .zero
            button.layer.shadowColor = UIColor.clear.cgColor
            button.layer.shadowPath = nil
     
            removeGlassBackground(from: button)
            button.backgroundColor = UIColor(hex: 0x181028, alpha: 0.96)
            button.tintColor = filled
                ? WardrobeTheme.accent(traitCollection)
                : WardrobeTheme.title(traitCollection).withAlphaComponent(0.86)
     
            button.imageView?.contentMode = .scaleAspectFit
            button.contentHorizontalAlignment = .center
            button.contentVerticalAlignment = .center
            button.setPreferredSymbolConfiguration(
                UIImage.SymbolConfiguration(pointSize: symbolPointSize, weight: .regular),
                forImageIn: .normal
            )
            button.setImage(UIImage(systemName: iconName), for: .normal)
        }

        private func enforceCircleButtons() {
            guard !didInstallCircleConstraints else { return }
            didInstallCircleConstraints = true

            [HeartButton, FilterButton, statsButton, plusButton].forEach { button in
                guard let button else { return }
                button.widthAnchor.constraint(equalTo: button.heightAnchor).isActive = true
            }
        }
     
        private func installGlassBackground(on view: UIView) {
            view.subviews
                .filter { $0.tag == searchGlassTag || $0 is UIVisualEffectView }
                .forEach { $0.removeFromSuperview() }
     
            let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
            blurView.tag = searchGlassTag
            blurView.frame = view.bounds
            blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            blurView.layer.cornerRadius = view.bounds.height / 2
            blurView.clipsToBounds = true
            blurView.isUserInteractionEnabled = false
            view.insertSubview(blurView, at: 0)
        }
     
        private func removeGlassBackground(from view: UIView) {
            view.subviews
                .filter { $0.tag == searchGlassTag || $0 is UIVisualEffectView }
                .forEach { $0.removeFromSuperview() }
        }
     
        private func refreshFavouriteIcon() {
            let isActive = homeVC?.showOnlyFavorites ?? false
            let imageName = isActive ? "heart.fill" : "heart"
            HeartButton.setImage(UIImage(systemName: imageName), for: .normal)
            HeartButton.tintColor = isActive
                ? WardrobeTheme.accent(traitCollection)
                : WardrobeTheme.title(traitCollection).withAlphaComponent(0.86)
        }
     
        private func applyTheme() {
            titleLabel.textColor = WardrobeTheme.title(traitCollection)
            contentView.backgroundColor = .clear
            heroHeightConstraint?.constant = 166
            heroGreetingLabel.isHidden = true
            heroTitleLabel.isHidden = true
            heroAvatarView.isHidden = true
            heroCard.backgroundColor = .clear
            heroImageView.image = nil
            heroImageView.alpha = 0
            heroOverlayView.backgroundColor = .clear
            heroCard.layer.shadowOpacity = 0
            heroCard.layer.borderWidth = 0
            heroCard.layer.borderColor = UIColor.clear.cgColor
        }
     
        func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            guard !isApplyingText else { return }
            homeVC?.filterItems(with: searchText)
        }
     
        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
        }
     
        @IBAction func filterTapped(_ sender: UIButton) {
            homeVC?.openFilterScreen()
        }
     
        @IBAction func heartTapped(_ sender: UIButton) {
            guard let homeVC else { return }
            homeVC.showOnlyFavorites.toggle()
            homeVC.collectionView.reloadData()
            refreshFavouriteIcon()
        }
     
        @objc private func plusTapped() {
            homeVC?.showAddItemOptions()
        }
     
        @objc private func statsTapped() {
            homeVC?.openStatsScreen()
        }
    }
