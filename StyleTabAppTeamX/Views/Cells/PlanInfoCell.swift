import UIKit

class PlanInfoCell: UICollectionViewCell {

    static let identifier = "PlanInfoCell"

    private let containerView = UIView()

    private let occasionTitle = UILabel()
    private let timeTitle = UILabel()

    private let occasionValue = UILabel()
    private let timeValue = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {

        contentView.backgroundColor = .clear

        containerView.backgroundColor = UIColor(white: 0.1, alpha: 1)
        containerView.layer.cornerRadius = 16
        containerView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])

        // titles
        occasionTitle.text = "Occasion"
        timeTitle.text = "Time"

        [occasionTitle, timeTitle].forEach {
            $0.textColor = .lightGray
            $0.font = .systemFont(ofSize: 14)
        }

        // values
        [occasionValue, timeValue].forEach {
            $0.textColor = .white
            $0.font = .systemFont(ofSize: 16, weight: .semibold)
            $0.textAlignment = .right
        }

        // stack
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16)
        ])

        let row1 = UIStackView(arrangedSubviews: [occasionTitle, occasionValue])
        row1.axis = .horizontal
        row1.distribution = .equalSpacing

        let row2 = UIStackView(arrangedSubviews: [timeTitle, timeValue])
        row2.axis = .horizontal
        row2.distribution = .equalSpacing

        stack.addArrangedSubview(row1)
        stack.addArrangedSubview(row2)
    }

    func configure(occasion: String, time: String) {
        occasionValue.text = occasion
        timeValue.text = time
    }
}
