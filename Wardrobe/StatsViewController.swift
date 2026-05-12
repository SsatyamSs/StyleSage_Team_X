//
//  StatsViewController.swift
//  end
//
//  Created by Shambhavi Gupta on 10/02/26.
//
import UIKit

class StatsViewController: UIViewController,
                           UICollectionViewDelegate,
                           UICollectionViewDataSource,
                           UICollectionViewDelegateFlowLayout {

    @IBOutlet weak var collectionView: UICollectionView!
    private let gradient = CAGradientLayer()
     
        // ✅ Cache the CategoryBreakdownCell height here in the VC.
        // Starts at 390 (matches CategoryBreakdownCell.currentHeight default).
        // Updated whenever the cell's inner content grows or shrinks.
        private var categoryBreakdownHeight: CGFloat = 390
     
        override func viewDidLoad() {
            super.viewDidLoad()
            overrideUserInterfaceStyle = .dark
     
            title = "Statistics"
            navigationController?.navigationBar.prefersLargeTitles = false
            applyTheme()
     
            collectionView.delegate = self
            collectionView.dataSource = self
            collectionView.backgroundColor = .clear
            collectionView.alwaysBounceVertical = true
     
            if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                // ✅ MUST be .zero — disables UIKit's auto-sizing so our
                //    sizeForItemAt is actually called. Without this the storyboard's
                //    automaticEstimatedItemSize overrides every size we return and
                //    cells collapse to 0-height, causing the crash.
                layout.estimatedItemSize = .zero
                layout.scrollDirection = .vertical
                layout.minimumLineSpacing = 20
                layout.sectionInset = UIEdgeInsets(top: 20, left: 24, bottom: 40, right: 24)
            }
     
            collectionView.register(UINib(nibName: "StatsSummaryCell", bundle: nil),
                                    forCellWithReuseIdentifier: "StatsSummaryCell")
            collectionView.register(UINib(nibName: "CategoryBreakdownCell", bundle: nil),
                                    forCellWithReuseIdentifier: "CategoryBreakdownCell")
            collectionView.register(UINib(nibName: "InsightsCell", bundle: nil),
                                    forCellWithReuseIdentifier: "InsightsCell")
            collectionView.register(UINib(nibName: "RecentlyDeletedContainerCell", bundle: nil),
                                    forCellWithReuseIdentifier: "RecentlyDeletedContainerCell")
        }
     
        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            applyTheme()
            collectionView.reloadData()
        }
     
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            gradient.frame = view.bounds
        }
     
        private func applyTheme() {
            navigationController?.navigationBar.tintColor = WardrobeTheme.accent(traitCollection)
            navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: WardrobeTheme.title(traitCollection)]
            view.backgroundColor = WardrobeTheme.background(traitCollection)
            collectionView?.backgroundColor = .clear
     
            gradient.removeFromSuperlayer()
            gradient.frame = view.bounds
            gradient.colors = [
                UIColor(red: 0.02, green: 0.02, blue: 0.05, alpha: 1).cgColor,
                UIColor(red: 0.05, green: 0.03, blue: 0.10, alpha: 1).cgColor,
                UIColor(red: 0.03, green: 0.02, blue: 0.07, alpha: 1).cgColor
            ]
            gradient.startPoint = CGPoint(x: 0.5, y: 0)
            gradient.endPoint = CGPoint(x: 0.5, y: 1)
            view.layer.insertSublayer(gradient, at: 0)
        }
     
        // MARK: - Data Source
     
        func collectionView(_ collectionView: UICollectionView,
                            numberOfItemsInSection section: Int) -> Int {
            return 4
        }
     
        func collectionView(_ collectionView: UICollectionView,
                            cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
     
            let store = WardrobeStore.shared
            let allItems = store.wardrobeItems
     
            switch indexPath.item {
     
            case 0:
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "StatsSummaryCell",
                    for: indexPath) as! StatsSummaryCell
                let totalItems = allItems.count
                let available = allItems.filter { $0.status == "Available" }.count
                let availableFits = "\(available)/\(totalItems)"
                cell.configure(totalItems: totalItems, availableFits: availableFits)
                return cell
     
            case 1:
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "CategoryBreakdownCell",
                    for: indexPath) as! CategoryBreakdownCell
     
                // ✅ When CategoryBreakdownCell's inner collection view grows/shrinks
                //    (user expands a category), it calls onHeightChanged.
                //    We update our cached height and invalidate only the layout —
                //    no full reload — so the outer cell resizes smoothly.
                cell.onHeightChanged = { [weak self, weak cell] in
                    guard let self = self, let cell = cell else { return }
     
                    let newHeight = cell.currentHeight + 68
                    guard newHeight != self.categoryBreakdownHeight else { return }
                    self.categoryBreakdownHeight = newHeight
     
                    UIView.animate(
                        withDuration: 0.4,
                        delay: 0,
                        usingSpringWithDamping: 0.85,
                        initialSpringVelocity: 0.2,
                        options: .curveEaseInOut
                    ) {
                        self.collectionView.performBatchUpdates(nil)
                    }
                }
                return cell
     
            case 2:
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "InsightsCell",
                    for: indexPath) as! InsightsCell
                cell.configure(with: allItems)
                return cell
     
            default:
                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "RecentlyDeletedContainerCell",
                    for: indexPath) as! RecentlyDeletedContainerCell
                cell.loadDeletedItems()
                return cell
            }
        }
     
        // MARK: - Cell Size
     
        func collectionView(_ collectionView: UICollectionView,
                            layout collectionViewLayout: UICollectionViewLayout,
                            sizeForItemAt indexPath: IndexPath) -> CGSize {
     
            let horizontalInset: CGFloat = 48
            let width = collectionView.bounds.width - horizontalInset
     
            switch indexPath.item {
            case 0:
                return CGSize(width: width, height: 118)
     
            case 1:
                // ✅ Use the cached height — always up-to-date, never reads visibleCells
                //    (which is unreliable during the first layout pass).
                return CGSize(width: width, height: categoryBreakdownHeight)
     
            case 2:
                return CGSize(width: width, height: 258)
     
            default:
                let deletedCount = WardrobeStore.shared.recentlyDeleted.count
                let headerHeight: CGFloat = 56
                if deletedCount == 0 {
                    return CGSize(width: width, height: headerHeight + 34)
                }
                let rowHeight: CGFloat = 60
                let spacing: CGFloat = 12
                let maxRows: CGFloat = 4
                let rows = min(CGFloat(deletedCount), maxRows)
                let contentHeight = (rows * rowHeight) + ((rows - 1) * spacing) + 24
                return CGSize(width: width, height: headerHeight + contentHeight + 34)
            }
        }
    }
     
