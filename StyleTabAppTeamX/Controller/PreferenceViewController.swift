//
//  PreferenceViewController.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 20/02/26.
//

import UIKit

final class PreferenceViewController: UIViewController {

    // MARK: - IBOutlets
    @IBOutlet weak var collectionView: UICollectionView!
    private var selectedColor: UIColor?
    private var selectedOccasion = ""
    private var selectedStyle = ""
    private var selectedFit = ""

    private var isFormValid: Bool {
        selectedColor != nil &&
        !selectedOccasion.isEmpty &&
        !selectedStyle.isEmpty &&
        !selectedFit.isEmpty
    }

        struct CardData {
            let title: String
            let options: [String]?
            let colors: [UIColor]?
        }

    enum Item {
        case card(CardData)
        case button(String)
        case secondaryButton(String)
    }

        private let items: [Item] = [

            .card(CardData(
                title: "PREFERRED COLOR",
                options: nil,
                colors: [
                    .black, .blue, .purple, .red, .orange,
                    .yellow, .green, .cyan, .lightGray, .darkGray
                ]
            )),

            .card(CardData(
                title: "OCCASION",
                options: ["Casual", "Work", "Party", "Formal"],
                colors: nil
            )),

            .card(CardData(
                title: "PREFERRED STYLE",
                options: ["None", "Professional", "Casual", "Trendy", "Elegant"],
                colors: nil
            )),

            .card(CardData(
                title: "PREFERRED FIT",
                options: ["None", "Slim Fit", "Regular", "Relaxed", "Oversized"],
                colors: nil
            )),

            .button("Generate Outfit"),
         
        ]

        override func viewDidLoad() {
            super.viewDidLoad()
            title = "AI Outfit Generation"
            view.backgroundColor = .black
            setupCollection()
            
            navigationItem.leftBarButtonItem = UIBarButtonItem(
                   barButtonSystemItem: .close,
                   target: self,
                   action: #selector(dismissSelf)
               )
        }
    @objc func dismissSelf() {
        dismiss(animated: true)
    }
 

    private func setupCollection() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .black

        collectionView.register(
            UINib(nibName: "CardViewCell", bundle: nil),
            forCellWithReuseIdentifier: "CardViewCell"
        )

        collectionView.register(
            UINib(nibName: "PrimaryButtonCell", bundle: nil),
            forCellWithReuseIdentifier: "PrimaryButtonCell"
        )
        
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 20
        layout.minimumInteritemSpacing = 0
        collectionView.collectionViewLayout = layout
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        collectionView.collectionViewLayout.invalidateLayout()

        // 🔥 ONLY FIX VISIBLE BUTTON CELLS AFTER FINAL LAYOUT
        DispatchQueue.main.async {
            for cell in self.collectionView.visibleCells {
                if let buttonCell = cell as? PrimaryButtonCell {
                    buttonCell.setNeedsLayout()
                }
            }
        }
    }
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {

        return UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
    }
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = collectionView.bounds.width - 32   // 🔥 important

        let item = items[indexPath.item]

        switch item {

        case .card:
            return CGSize(width: width, height: 140)

        case .button, .secondaryButton:
            return CGSize(width: width, height: 60)
        }
    }
    
    }


extension PreferenceViewController: UICollectionViewDelegate,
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

            if let colors = data.colors {
                cell.configureColors(title: data.title, colors: colors)
                cell.onColorSelected = { [weak self] color in
                    self?.selectedColor = color
                    self?.updateGenerateButton()
                }
            } else {
                cell.configure(title: data.title, options: data.options ?? [])
                cell.onOptionSelected = { [weak self] value in
                    guard let self else { return }
                    switch data.title {
                    case "OCCASION":
                        self.selectedOccasion = value
                    case "PREFERRED STYLE":
                        self.selectedStyle = value
                    case "PREFERRED FIT":
                        self.selectedFit = value
                    default:
                        break
                    }
                    self.updateGenerateButton()
                }
            }

            return cell

        case .button(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            cell.configure(title: title, style: isFormValid ? .primary : .disabled)

            cell.onTap = { [weak self] in
                guard let self = self else { return }
                guard self.isFormValid else { return }

                let storyboard = UIStoryboard(name: "Main", bundle: nil)

                let vc = storyboard.instantiateViewController(
                    withIdentifier: "AIOutfitResultViewController"
                ) as! AIOutfitResultViewController

                vc.title = "AI Outfit Generation"

                self.presentFullSheet(vc)           }

            return cell
        case .secondaryButton(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            cell.configure(title: title, style: .secondary)

            return cell
        }
    }
    func presentHalfSheet(_ vc: UIViewController) {
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .pageSheet

            if let sheet = nav.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }

            present(nav, animated: true)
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

    private func updateGenerateButton() {
        guard let index = items.firstIndex(where: {
            if case .button = $0 { return true }
            return false
        }) else { return }

        let indexPath = IndexPath(item: index, section: 0)
        if let cell = collectionView.cellForItem(at: indexPath) as? PrimaryButtonCell {
            cell.configure(title: "Generate Outfit", style: isFormValid ? .primary : .disabled)
        }
    }
}
