//////  PlannerContainerCell.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 09/02/26.
//
import UIKit

// MARK: - Model

struct CalendarDay {
    let date: Date
    let dayName: String
    let dayNumber: String
}

// MARK: - Cell

final class PlannerContainerCell: UICollectionViewCell,
                                  UICollectionViewDataSource,
                                  UICollectionViewDelegateFlowLayout {

    static let reuseIdentifier = "PlannerContainerCell"
    var onDateSelected: ((Date) -> Void)?

    // MARK: - UI
    private let containerView = UIView()
    private let monthLabel = UILabel()
    private let calendarCollectionView: UICollectionView
    private let outfitsCollectionView: UICollectionView
    private var outfitsHeightConstraint: NSLayoutConstraint!
    private let backgroundGradient = CAGradientLayer()
    private let borderGradient = CAGradientLayer()
    private let monthTapButton = UIButton(type: .system)
    

    // MARK: - State

    private var days: [CalendarDay] = []
    private var selectedIndex: Int = 0
    private var outfits: [String] = []

    // MARK: - Mock Data

    private let outfitData: [Int: [String]] = [
        1: ["Gym Outfit", "Casual Hoodie"],
        2: ["Office Look"],
        4: ["Dinner Date"],
        6: ["Travel Fit"]
    ]
    override func layoutSubviews() {
        super.layoutSubviews()
        applyGradientIfNeeded()
    }
    private func applyGradientIfNeeded() {
        backgroundGradient.frame = containerView.bounds
        backgroundGradient.cornerRadius = containerView.layer.cornerRadius
        borderGradient.frame = containerView.bounds
        borderGradient.cornerRadius = containerView.layer.cornerRadius
        if let borderMask = borderGradient.mask as? CAShapeLayer {
            borderMask.path = UIBezierPath(
                roundedRect: containerView.bounds.insetBy(dx: 0.6, dy: 0.6),
                cornerRadius: containerView.layer.cornerRadius
            ).cgPath
        }

        if backgroundGradient.superlayer == nil {
            containerView.layer.insertSublayer(backgroundGradient, at: 0)
        }

        if borderGradient.superlayer == nil {
            containerView.layer.insertSublayer(borderGradient, above: backgroundGradient)
        }
    }
    override func didMoveToWindow() {
        super.didMoveToWindow()

        // ensures layout is completed before applying gradient
        DispatchQueue.main.async { [weak self] in
            self?.layoutIfNeeded()
            self?.applyGradientIfNeeded()
        }
    }
    // MARK: - Init

    override init(frame: CGRect) {

        let calendarLayout = UICollectionViewFlowLayout()
        calendarLayout.scrollDirection = .horizontal
        calendarLayout.minimumLineSpacing = 12

        calendarCollectionView = UICollectionView(frame: .zero, collectionViewLayout: calendarLayout)

        let outfitLayout = UICollectionViewFlowLayout()
        outfitLayout.scrollDirection = .horizontal
        outfitLayout.minimumLineSpacing = 12

        outfitsCollectionView = UICollectionView(frame: .zero, collectionViewLayout: outfitLayout)

        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupUI() {
        contentView.backgroundColor = .clear

        contentView.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])

        containerView.backgroundColor = UIColor(white: 0.08, alpha: 1)
        containerView.layer.cornerRadius = 12
        containerView.layer.masksToBounds = true
        backgroundGradient.colors = [
            UIColor(red: 0.10, green: 0.08, blue: 0.22, alpha: 1).cgColor,
            UIColor(red: 0.04, green: 0.04, blue: 0.12, alpha: 1).cgColor,
            UIColor(red: 0.01, green: 0.01, blue: 0.05, alpha: 1).cgColor
        ]

        backgroundGradient.locations = [0.0, 0.5, 1.0]

        backgroundGradient.startPoint = CGPoint(x: 0, y: 0)
        backgroundGradient.endPoint = CGPoint(x: 1, y: 1)

        borderGradient.colors = [
            UIColor(red: 0.75, green: 0.28, blue: 1, alpha: 0.45).cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor,
            UIColor(red: 0.22, green: 0.18, blue: 0.75, alpha: 0.22).cgColor
        ]
        borderGradient.startPoint = CGPoint(x: 0, y: 0)
        borderGradient.endPoint = CGPoint(x: 1, y: 1)
        borderGradient.mask = {
            let shape = CAShapeLayer()
            shape.lineWidth = 1.2
            shape.fillColor = UIColor.clear.cgColor
            shape.strokeColor = UIColor.white.cgColor
            return shape
        }()

        setupMonthLabel()
        setupCollections()
        setupLayout()
        setupData()
    }

    private func setupMonthLabel() {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        monthLabel.text = formatter.string(from: Date())

        monthLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        monthLabel.textColor = UIColor(red: 0.91, green: 0.29, blue: 1, alpha: 1)
        monthLabel.setContentHuggingPriority(.required, for: .horizontal)
        monthLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        monthTapButton.backgroundColor = .clear
        monthTapButton.tintColor = UIColor(red: 0.91, green: 0.29, blue: 1, alpha: 1)
        monthTapButton.setTitle(formatter.string(from: Date()), for: .normal)
        monthTapButton.setTitleColor(UIColor(red: 0.91, green: 0.29, blue: 1, alpha: 1), for: .normal)
        monthTapButton.setImage(UIImage(systemName: "chevron.right"), for: .normal)
        monthTapButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        monthTapButton.semanticContentAttribute = .forceRightToLeft
        monthTapButton.contentHorizontalAlignment = .leading
        monthTapButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: -4)
        monthTapButton.addTarget(self, action: #selector(openCalendar), for: .touchUpInside)
    }

    private func setupCollections() {
        [calendarCollectionView, outfitsCollectionView].forEach {
            $0.backgroundColor = .clear
            $0.showsHorizontalScrollIndicator = false
            $0.dataSource = self
            $0.delegate = self
        }
        calendarCollectionView.clipsToBounds = false
        calendarCollectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 16)
        outfitsCollectionView.isHidden = true

        calendarCollectionView.register(
            PlannerDateCell.self,
            forCellWithReuseIdentifier: PlannerDateCell.reuseIdentifier
        )

        outfitsCollectionView.register(
            PlannerOutfitCell.self,
            forCellWithReuseIdentifier: PlannerOutfitCell.reuseIdentifier
        )
    }

    private func setupLayout() {
        containerView.addSubview(monthTapButton)
        containerView.addSubview(calendarCollectionView)
        containerView.addSubview(outfitsCollectionView)

        monthTapButton.translatesAutoresizingMaskIntoConstraints = false
        calendarCollectionView.translatesAutoresizingMaskIntoConstraints = false
        outfitsCollectionView.translatesAutoresizingMaskIntoConstraints = false

        outfitsHeightConstraint = outfitsCollectionView.heightAnchor.constraint(equalToConstant: 0)

        NSLayoutConstraint.activate([
            monthTapButton.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            monthTapButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 18),
            monthTapButton.trailingAnchor.constraint(lessThanOrEqualTo: containerView.trailingAnchor, constant: -16),
            monthTapButton.heightAnchor.constraint(equalToConstant: 22),

            calendarCollectionView.topAnchor.constraint(equalTo: monthTapButton.bottomAnchor, constant: 20),
            calendarCollectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 18),
            calendarCollectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            calendarCollectionView.heightAnchor.constraint(equalToConstant: 68),

            outfitsCollectionView.topAnchor.constraint(equalTo: calendarCollectionView.bottomAnchor, constant: 16),
            outfitsCollectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            outfitsCollectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),

            outfitsHeightConstraint,
            outfitsCollectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16)
        ])

        containerView.bringSubviewToFront(monthTapButton)
    }

    private func setupData() {
        days = generateCurrentWeek()
        calendarCollectionView.reloadData()
    }

    // MARK: - Data Generation

    private func generateCurrentWeek() -> [CalendarDay] {
        var result: [CalendarDay] = []
        let calendar = Calendar.current
        let today = Date()

        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: i, to: today) {

                let formatter = DateFormatter()

                formatter.dateFormat = "EEE"
                let dayName = formatter.string(from: date)

                formatter.dateFormat = "d"
                let dayNumber = formatter.string(from: date)

                result.append(CalendarDay(date: date, dayName: dayName, dayNumber: dayNumber))
            }
        }
        return result
    }

    // MARK: - DataSource

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return collectionView == calendarCollectionView ? days.count : outfits.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        if collectionView == calendarCollectionView {

            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: PlannerDateCell.reuseIdentifier,
                for: indexPath
            ) as! PlannerDateCell

            let day = days[indexPath.item]

            cell.configure(
                day: day.dayName,
                date: day.dayNumber,
                selected: indexPath.item == selectedIndex,
                hasEvent: false
            )

            return cell
        }

        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PlannerOutfitCell.reuseIdentifier,
            for: indexPath
        ) as! PlannerOutfitCell

        if outfits.isEmpty {
            cell.configure(title: "Add Outfit", image: UIImage(systemName: "plus"))
        } else {
            cell.configure(title: outfits[indexPath.item], image: nil)
        }

        return cell
    }

    // MARK: - Selection

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard collectionView == calendarCollectionView else { return }

        selectedIndex = indexPath.item

        let selectedDate = days[indexPath.item].date

        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()

        loadOutfits(for: selectedDate)
        calendarCollectionView.reloadData()

        // ✅ CORRECT FLOW
        onDateSelected?(selectedDate)
    }

  

    // MARK: - Layout

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        if collectionView == calendarCollectionView {
            return CGSize(width: 58, height: 66)
        } else {
            return CGSize(width: 110, height: 140)
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        return collectionView == calendarCollectionView
        ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 12)
        : .zero
    }

    // MARK: - Helpers

    private func loadOutfits(for date: Date) {
        let day = Calendar.current.component(.day, from: date)

        outfits = outfitData[day] ?? []

        outfitsHeightConstraint.constant = 0
        outfitsCollectionView.isHidden = true

        outfitsCollectionView.reloadData()
    }
    @objc private func openCalendar() {
        let vc = CalendarViewController()
        vc.modalPresentationStyle = .pageSheet
        vc.onDateSelected = { [weak self] date in
            self?.onDateSelected?(date)
        }
        parentViewController?.present(vc, animated: true)
    }
  

}
extension UIView {
    var parentViewController: UIViewController? {
        var parentResponder: UIResponder? = self
        while parentResponder != nil {
            parentResponder = parentResponder?.next
            if let vc = parentResponder as? UIViewController {
                return vc
            }
        }
        return nil
    }
}
