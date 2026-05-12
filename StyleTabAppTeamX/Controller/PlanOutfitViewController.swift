//
//  PlanOutfitViewController.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 18/03/26.


import UIKit

final class PlanOutfitViewController: UIViewController {

    @IBOutlet weak var collectionView: UICollectionView!
    // MARK: - State (ALL required fields)
    private var selectedOccasion: String = ""
    private var selectedTime: String = ""
    private var selectedStyle: String = ""
    private var selectedFit: String = ""
    private var selectedColor: UIColor?

    private var isFormValid: Bool {
        return !selectedOccasion.isEmpty &&
               !selectedTime.isEmpty &&
               !selectedStyle.isEmpty &&
               !selectedFit.isEmpty &&
               selectedColor != nil
    }

    // MARK: - Error Label
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "⚠️ Please fill all required fields"
        label.textColor = .systemRed
        label.font = UIFont.systemFont(ofSize: 13)
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()

    // MARK: - Models
    struct CardData {
        let title: String
        let options: [String]?
        let colors: [UIColor]?
    }

    enum Item {
        case card(CardData)
        case button(title: String)
    }

    var selectedDate: Date?
    private var items: [Item] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black

        setupNavigation()
        setupData()
        setupCollection()
        setupErrorLabel()
    }

    // MARK: - Setup
    private func setupErrorLabel() {
        view.addSubview(errorLabel)
        errorLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            errorLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -80),
            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupNavigation() {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        let dateString = formatter.string(from: selectedDate ?? Date())

        let titleLabel = UILabel()
        titleLabel.text = "Plan Outfit"
        titleLabel.textColor = .white
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)

        let dateLabel = UILabel()
        dateLabel.text = dateString
        dateLabel.textColor = .lightGray
        dateLabel.font = UIFont.systemFont(ofSize: 14)

        let stack = UIStackView(arrangedSubviews: [titleLabel, dateLabel])
        stack.axis = .vertical
        stack.alignment = .center

        navigationItem.titleView = stack
    }

    private func setupData() {
        items = [
            .card(CardData(title: "TIME", options: nil, colors: nil)),
            .card(CardData(title: "OCCASION", options: ["Casual", "Work", "Party", "Formal"], colors: nil)),
            .card(CardData(title: "PREFERRED COLOR", options: nil, colors: [
                .black, .blue, .purple, .red, .orange,
                .yellow, .green, .cyan, .lightGray, .darkGray
            ])),
            .card(CardData(title: "PREFERRED STYLE", options: ["Professional", "Casual", "Trendy", "Elegant"], colors: nil)),
            .card(CardData(title: "PREFERRED FIT", options: ["Slim Fit", "Regular", "Relaxed", "Oversized"], colors: nil)),

            .button(title: "Generate Outfit")
        ]
    }

    private func setupCollection() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .black

        collectionView.register(UINib(nibName: "CardViewCell", bundle: nil),
                                forCellWithReuseIdentifier: "CardViewCell")

        collectionView.register(UINib(nibName: "PrimaryButtonCell", bundle: nil),
                                forCellWithReuseIdentifier: "PrimaryButtonCell")

        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 20
        collectionView.collectionViewLayout = layout
    }

    // MARK: - Button Update (no reload)
    private func updateButtonState() {
        for (index, item) in items.enumerated() {
            if case .button(let title) = item {
                let indexPath = IndexPath(item: index, section: 0)

                if let cell = collectionView.cellForItem(at: indexPath) as? PrimaryButtonCell {
                    let isEnabled = isFormValid

                    let style: PrimaryButtonCell.ButtonStyle =
                        (title == "Generate Outfit" && isEnabled) ? .primary : .disabled

                    cell.configure(title: title, style: style)
                    cell.alpha = 1.0
                }
            }
        }
    }
}

// MARK: - CollectionView
extension PlanOutfitViewController: UICollectionViewDelegate,
                                    UICollectionViewDataSource,
                                    UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        let item = items[indexPath.item]

        switch item {

        case .card(let data):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "CardViewCell",
                for: indexPath
            ) as! CardViewCell

            switch data.title {

            case "TIME":
                cell.configureTime(title: data.title)
                cell.onTimeSelected = { [weak self] value in
                    self?.selectedTime = value
                    self?.errorLabel.isHidden = true
                    self?.updateButtonState()
                }

            case "OCCASION":
                cell.configure(title: data.title, options: data.options ?? [])
                cell.onOptionSelected = { [weak self] value in
                    self?.selectedOccasion = value
                    self?.errorLabel.isHidden = true
                    self?.updateButtonState()
                }

            case "PREFERRED STYLE":
                cell.configure(title: data.title, options: data.options ?? [])
                cell.onOptionSelected = { [weak self] value in
                    self?.selectedStyle = value
                    self?.errorLabel.isHidden = true
                    self?.updateButtonState()
                }

            case "PREFERRED FIT":
                cell.configure(title: data.title, options: data.options ?? [])
                cell.onOptionSelected = { [weak self] value in
                    self?.selectedFit = value
                    self?.errorLabel.isHidden = true
                    self?.updateButtonState()
                }

            case "PREFERRED COLOR":
                cell.configureColors(title: data.title, colors: data.colors ?? [])
                cell.onColorSelected = { [weak self] color in
                    self?.selectedColor = color
                    self?.errorLabel.isHidden = true
                    self?.updateButtonState()
                }

            default:
                break
            }

            return cell

        case .button(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            let isEnabled = isFormValid

            let style: PrimaryButtonCell.ButtonStyle =
                (title == "Generate Outfit" && isEnabled) ? .primary : .disabled

            cell.configure(title: title, style: style)
            cell.alpha = 1.0

            cell.onTap = { [weak self] in
                guard let self = self else { return }

                if !self.isFormValid {
                    self.errorLabel.isHidden = false
                    return
                }

                self.errorLabel.isHidden = true

                if title == "Generate Outfit" {
                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyboard.instantiateViewController(
                        withIdentifier: "PlanOutfitResultViewController"
                    ) as! PlanOutfitResultViewController

                    vc.occasion = self.selectedOccasion
                    vc.time = self.selectedTime
                    vc.selectedDate = self.selectedDate
//                    vc.selectedColor = selectedColor
//                    vc.selectedStyle = selectedStyle
//                    vc.selectedFit = selectedFit

                    self.presentFullSheet(vc)
                }
            }

            return cell
        }
    }

    // MARK: - Layout
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = collectionView.frame.width - 32

        switch items[indexPath.item] {
        case .card:
            return CGSize(width: width, height: 140)
        case .button:
            return CGSize(width: width, height: 56)
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {

        return UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
    }

    func presentFullSheet(_ vc: UIViewController) {
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .pageSheet

        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }

        present(nav, animated: true)
    }
}
