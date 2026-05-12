//
//  CardViewCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 18/03/26.
//

import UIKit

final class CardViewCell: UICollectionViewCell {

    // MARK: - IBOutlets
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var containerView: UIView!
    private let cardGradient = CAGradientLayer()

    // MARK: - Callbacks
    var onOptionSelected: ((String) -> Void)?
    var onTimeSelected: ((String) -> Void)?
    var onColorSelected: ((UIColor) -> Void)?

    // MARK: - Types
    private enum CardType {
        case options
        case colors
        case time
    }

    // MARK: - Data
    private var cardType: CardType = .options
    private var options: [String] = []
    private var colorOptions: [UIColor] = []
    private var selectedIndex: Int?
    private var selectedTime: Date = Date()

    // MARK: - Lifecycle
    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
        setupCollection()

        // 🔥 IMPORTANT: reload after layout pass
        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        cardGradient.frame = containerView.bounds
        cardGradient.cornerRadius = containerView.layer.cornerRadius
    }

    // MARK: - Setup
    private func setupUI() {
        containerView.layer.cornerRadius = 20
        containerView.backgroundColor = UIColor(red: 0.06, green: 0.04, blue: 0.13, alpha: 1)
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(red: 0.52, green: 0.20, blue: 0.96, alpha: 0.45).cgColor
        containerView.clipsToBounds = true

        cardGradient.colors = [
            UIColor(red: 0.15, green: 0.07, blue: 0.31, alpha: 0.92).cgColor,
            UIColor(red: 0.07, green: 0.05, blue: 0.17, alpha: 0.98).cgColor,
            UIColor(red: 0.04, green: 0.03, blue: 0.10, alpha: 1).cgColor
        ]
        cardGradient.locations = [0.0, 0.48, 1.0]
        cardGradient.startPoint = CGPoint(x: 0, y: 0)
        cardGradient.endPoint = CGPoint(x: 1, y: 1)
        containerView.layer.insertSublayer(cardGradient, at: 0)
        titleLabel.textColor = UIColor(red: 0.80, green: 0.62, blue: 1.00, alpha: 0.92)
    }

    private func setupCollection() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false

        collectionView.register(
            UINib(nibName: "OptionSelectionCell", bundle: nil),
            forCellWithReuseIdentifier: "OptionSelectionCell"
        )

        collectionView.register(
            UINib(nibName: "ColorSelectionCell", bundle: nil),
            forCellWithReuseIdentifier: "ColorSelectionCell"
        )

        collectionView.register(
            UINib(nibName: "TimeSelectionCell", bundle: nil),
            forCellWithReuseIdentifier: "TimeSelectionCell"
        )

        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 4, left: 0, bottom: 0, right: 16)

        collectionView.collectionViewLayout = layout
    }

    // MARK: - Configure

    func configure(title: String, options: [String]) {
        titleLabel.text = title
        self.options = options
        self.cardType = .options
        selectedIndex = nil

        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }

    func configureColors(title: String, colors: [UIColor]) {
        titleLabel.text = title
        self.colorOptions = colors
        self.cardType = .colors
        selectedIndex = nil

        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }

    func configureTime(title: String) {
        titleLabel.text = title
        self.cardType = .time

        DispatchQueue.main.async {
            self.collectionView.reloadData()
        }
    }
}

// MARK: - CollectionView

extension CardViewCell: UICollectionViewDelegate,
                        UICollectionViewDataSource,
                        UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {

        switch cardType {
        case .colors:
            return colorOptions.count
        case .time:
            return 1
        case .options:
            return options.count
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        switch cardType {

        case .colors:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "ColorSelectionCell",
                for: indexPath
            ) as! ColorSelectionCell

            let isSelected = indexPath.item == selectedIndex
            cell.configure(color: colorOptions[indexPath.item], isSelected: isSelected)
            return cell

        case .time:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "TimeSelectionCell",
                for: indexPath
            ) as! TimeSelectionCell

            let formatter = DateFormatter()
            formatter.dateFormat = "hh:mm a"
            let timeString = formatter.string(from: selectedTime)

            cell.configure(title: timeString)
            return cell

        case .options:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "OptionSelectionCell",
                for: indexPath
            ) as! OptionSelectionCell

            let isSelected = indexPath.item == selectedIndex
            cell.configure(title: options[indexPath.item], isSelected: isSelected)
            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {

        switch cardType {

        case .time:
            let picker = UIDatePicker()
            picker.datePickerMode = .time
            picker.preferredDatePickerStyle = .wheels

            let alert = UIAlertController(
                title: "Select Time",
                message: "\n\n\n\n\n\n\n\n",
                preferredStyle: .actionSheet
            )

            picker.frame = CGRect(x: 0, y: 20, width: 250, height: 150)
            alert.view.addSubview(picker)

            alert.addAction(UIAlertAction(title: "Done", style: .default) { _ in
                self.selectedTime = picker.date

                let formatter = DateFormatter()
                formatter.dateFormat = "hh:mm a"
                let timeString = formatter.string(from: self.selectedTime)

                self.onTimeSelected?(timeString)
                collectionView.reloadData()
            })

            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

            parentViewController?.present(alert, animated: true)

        case .colors:
            selectedIndex = indexPath.item
            let selectedColor = colorOptions[indexPath.item]
            onColorSelected?(selectedColor)
            collectionView.reloadData()

        case .options:
            selectedIndex = indexPath.item
            let selectedValue = options[indexPath.item]
            onOptionSelected?(selectedValue)
            collectionView.reloadData()
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        switch cardType {

        case .colors:
            return CGSize(width: 44, height: 44)

        case .time:
            return CGSize(width: 90, height: 44)

        case .options:
            let text = options[indexPath.item]
            let width = text.size(withAttributes: [
                .font: UIFont.systemFont(ofSize: 15, weight: .medium)
            ]).width

            return CGSize(width: width + 48, height: 44)
        }
    }
}
