import UIKit

final class CategoryStatsPopupViewController: UIViewController {

    private let category: CategoryType
    private let dimView = UIView()
    private let cardView = UIView()
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    init(category: CategoryType) {
        self.category = category
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBase()
        buildContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        applyPurpleGlow(cardView, cornerRadius: 26)
    }

    private func setupBase() {
        view.backgroundColor = .clear

        dimView.translatesAutoresizingMaskIntoConstraints = false
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.62)
        view.addSubview(dimView)

        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(dismissTapped))
        dimView.addGestureRecognizer(dismissTap)

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = UIColor(red: 0.04, green: 0.02, blue: 0.08, alpha: 0.96)
        cardView.layer.cornerRadius = 26
        cardView.clipsToBounds = false
        view.addSubview(cardView)

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        cardView.addSubview(scrollView)

        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 16
        scrollView.addSubview(stackView)

        let heightConstraint = cardView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.68)
        heightConstraint.priority = .defaultHigh

        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            cardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
            cardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            cardView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            cardView.heightAnchor.constraint(lessThanOrEqualTo: view.heightAnchor, multiplier: 0.72),
            heightConstraint,

            scrollView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 14),
            scrollView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -14),
            scrollView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            scrollView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),

            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
    }

    private func buildContent() {
        let items = WardrobeStore.shared.items(for: category)

        let headerRow = UIStackView()
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.spacing = 12

        let titleLabel = UILabel()
        titleLabel.text = displayTitle(for: category)
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)

        let closeButton = UIButton(type: .system)
        closeButton.tintColor = .white
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.backgroundColor = UIColor.white.withAlphaComponent(0.09)
        closeButton.layer.cornerRadius = 17
        closeButton.addTarget(self, action: #selector(dismissTapped), for: .touchUpInside)
        closeButton.widthAnchor.constraint(equalToConstant: 34).isActive = true
        closeButton.heightAnchor.constraint(equalToConstant: 34).isActive = true

        headerRow.addArrangedSubview(titleLabel)
        headerRow.addArrangedSubview(UIView())
        headerRow.addArrangedSubview(closeButton)
        stackView.addArrangedSubview(headerRow)

        let subcategories = Dictionary(grouping: items, by: { $0.subCategory })
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }

        stackView.addArrangedSubview(sectionLabel("SUB-CATEGORIES"))
        stackView.addArrangedSubview(makeSubcategoryGrid(subcategories))

        stackView.addArrangedSubview(sectionLabel("INSIGHTS"))

        let insightGrid = UIStackView()
        insightGrid.axis = .vertical
        insightGrid.spacing = 12
        insightGrid.addArrangedSubview(makeInsightRow([
            ("TOP COLOUR", capitalizedDisplay(WardrobeStore.shared.topColor(in: category)), "paintpalette"),
            ("LEAST PICKED", WardrobeStore.shared.leastPicked(in: category), symbolName(for: category))
        ]))
        insightGrid.addArrangedSubview(makeInsightRow([
            ("AVAILABLE FITS", WardrobeStore.shared.availableFits(in: category), "hanger"),
            ("TOP BRAND", WardrobeStore.shared.topBrand(in: category), "tag")
        ]))
        stackView.addArrangedSubview(insightGrid)
    }

    private func makeInsightTile(title: String, value: String, iconName: String) -> UIView {
        let view = UIView()
        view.heightAnchor.constraint(equalToConstant: 94).isActive = true
        stylePopupTile(view)

        let iconCircle = makeIconCircle(iconName: iconName, tint: UIColor(red: 0.75, green: 0.26, blue: 1, alpha: 1))

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = UIColor(red: 0.72, green: 0.45, blue: 1.0, alpha: 1)
        titleLabel.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78
        titleLabel.lineBreakMode = .byClipping

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.textColor = .white
        valueLabel.font = UIFont.systemFont(ofSize: 17, weight: .bold)
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.58
        valueLabel.numberOfLines = 2
        valueLabel.lineBreakMode = .byWordWrapping

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 5
        stack.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [iconCircle, stack])
        row.translatesAutoresizingMaskIntoConstraints = false
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        view.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 10),
            row.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -10),
            row.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        return view
    }

    private func makeSubcategoryGrid(_ subcategories: [(key: String, value: Int)]) -> UIStackView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 10

        let entries = subcategories.isEmpty ? [("No items yet", 0)] : subcategories.map { ($0.key, $0.value) }
        var index = 0
        while index < entries.count {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 10
            row.distribution = .fillEqually
            for column in 0..<2 {
                let entryIndex = index + column
                if entryIndex < entries.count {
                    row.addArrangedSubview(makeSubcategoryTile(name: entries[entryIndex].0, count: entries[entryIndex].1))
                } else {
                    let spacer = UIView()
                    spacer.backgroundColor = .clear
                    row.addArrangedSubview(spacer)
                }
            }
            grid.addArrangedSubview(row)
            index += 2
        }

        return grid
    }

    private func makeSubcategoryTile(name: String, count: Int) -> UIView {
        let view = UIView()
        view.heightAnchor.constraint(equalToConstant: 92).isActive = true
        stylePopupTile(view)

        let iconCircle = makeIconCircle(iconName: symbolName(for: category), tint: UIColor(red: 0.95, green: 0.28, blue: 1, alpha: 1))

        let countLabel = UILabel()
        countLabel.text = "\(count)"
        countLabel.textColor = .white
        countLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)

        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.textColor = UIColor.white.withAlphaComponent(0.72)
        nameLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.7

        let textStack = UIStackView(arrangedSubviews: [countLabel, nameLabel])
        textStack.axis = .vertical
        textStack.spacing = 3

        let row = UIStackView(arrangedSubviews: [iconCircle, textStack])
        row.translatesAutoresizingMaskIntoConstraints = false
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 14
        view.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            row.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        return view
    }

    private func makeInsightRow(_ values: [(String, String, String)]) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 12
        row.distribution = .fillEqually

        values.forEach { title, value, iconName in
            row.addArrangedSubview(makeInsightTile(title: title, value: value, iconName: iconName))
        }

        return row
    }

    private func sectionLabel(_ title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.textColor = UIColor(red: 0.68, green: 0.28, blue: 1.0, alpha: 1)
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        return label
    }

    private func makeIconCircle(iconName: String, tint: UIColor) -> UIView {
        let circle = UIView()
        circle.translatesAutoresizingMaskIntoConstraints = false
        circle.backgroundColor = UIColor.black.withAlphaComponent(0.24)
        circle.layer.cornerRadius = 23
        circle.layer.borderWidth = 1.2
        circle.layer.borderColor = tint.withAlphaComponent(0.75).cgColor
        circle.layer.shadowColor = tint.cgColor
        circle.layer.shadowOpacity = 0.42
        circle.layer.shadowRadius = 10
        circle.layer.shadowOffset = .zero
        NSLayoutConstraint.activate([
            circle.widthAnchor.constraint(equalToConstant: 46),
            circle.heightAnchor.constraint(equalToConstant: 46)
        ])

        let iconView = UIImageView(image: UIImage(systemName: iconName))
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = tint
        iconView.contentMode = .scaleAspectFit
        circle.addSubview(iconView)

        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: circle.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: circle.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 22),
            iconView.heightAnchor.constraint(equalToConstant: 22)
        ])

        return circle
    }

    private func capitalizedDisplay(_ value: String) -> String {
        guard value != "-" else { return value }
        return value.prefix(1).uppercased() + value.dropFirst()
    }

    private func stylePopupTile(_ view: UIView) {
        view.backgroundColor = UIColor(red: 0.11, green: 0.05, blue: 0.22, alpha: 0.82)
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor(red: 0.77, green: 0.29, blue: 1, alpha: 0.65).cgColor
        view.layer.shadowColor = UIColor(red: 0.74, green: 0.24, blue: 1, alpha: 1).cgColor
        view.layer.shadowOpacity = 0.3
        view.layer.shadowRadius = 12
        view.layer.shadowOffset = .zero
    }

    private func symbolName(for category: CategoryType) -> String {
        switch category {
        case .upper:
            return "tshirt"
        case .bottoms:
            return "figure.stand"
        case .dresses:
            return "person.fill"
        case .outerwear:
            return "jacket"
        case .shoes:
            return "shoeprints.fill"
        case .accessories:
            return "handbag"
        case .outfit:
            return "hanger"
        }
    }

    private func displayTitle(for category: CategoryType) -> String {
        switch category {
        case .upper:
            return "Upper"
        case .bottoms:
            return "Bottoms"
        case .dresses:
            return "Dresses"
        case .outerwear:
            return "Outerwear"
        case .shoes:
            return "Shoes"
        case .accessories:
            return "Accessories"
        case .outfit:
            return "Outfits"
        }
    }

    @objc private func dismissTapped() {
        dismiss(animated: true)
    }
}
