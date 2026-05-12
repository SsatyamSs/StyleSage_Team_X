//
//  ItemDetailSheetVC 2.swift
//  end
//
//  Created by Udit Singh Bisht on 11/04/26.
//
 
//
//  ItemDetailSheetVC.swift
//  end
//
 
import UIKit
 
// MARK: - Main View Controller
 
class ItemDetailSheetVC: UIViewController {
 
    var item: ClothingItem?
 
    @IBOutlet weak var tableView: UITableView!
 
    private enum RowType {
        case header
        case image
        case summary
        case actions
        case detailCard
    }
 
    private let rows: [RowType] = [.header, .image, .summary, .actions, .detailCard]
 
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        applyTheme()
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = true
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 22, right: 0)
        tableView.dataSource = self
        tableView.delegate   = self
 
        if let sheet = sheetPresentationController {
            sheet.delegate = self
        }
 
        tableView.reloadData()
    }

    private func applyTheme() {
        view.backgroundColor = WardrobeTheme.background(traitCollection)
        tableView?.backgroundColor = WardrobeTheme.background(traitCollection)
    }
}
 
// MARK: - Sheet Delegate
 
extension ItemDetailSheetVC: UISheetPresentationControllerDelegate {
    func sheetPresentationControllerDidChangeSelectedDetentIdentifier(
        _ sheet: UISheetPresentationController
    ) {
        tableView.isScrollEnabled = sheet.selectedDetentIdentifier == .large
    }
}
 
// MARK: - TableView DataSource & Delegate
 
extension ItemDetailSheetVC: UITableViewDataSource, UITableViewDelegate {
 
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        rows.count
    }
 
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
 
        switch rows[indexPath.row] {
 
        case .header:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "HeaderInfoCell", for: indexPath) as! HeaderInfoCell
            cell.configure(with: item)
            cell.onDeleteTapped = { [weak self] in
                self?.confirmDelete()
            }
            return cell
 
        case .image:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "ImageCell", for: indexPath) as! ImageCell
            cell.configure(with: item)
            cell.onFavouriteTapped = { [weak self] in
                self?.toggleFavourite()
            }
            return cell
 
        case .summary:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "SummaryCell", for: indexPath) as! SummaryCell
            cell.configure(with: item)
            cell.onStatusTapped = { [weak self] in
                self?.showStatusPicker()
            }
            return cell
 
        case .actions:
            // ✅ FIX: pass item and condition tap handler
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "ActionsCell", for: indexPath) as! ActionsCell
            cell.configure(with: item)
            cell.onConditionTapped = { [weak self] in
                self?.showConditionPicker()
            }
            cell.onTryTapped = { [weak self] in
                self?.startTryOnFlow()
            }
            cell.onStyleTapped = { [weak self] in
                self?.startTryOnFlow()
            }
            return cell
 
        case .detailCard:
            let cell = tableView.dequeueReusableCell(
                withIdentifier: "DetailCardCell", for: indexPath) as! DetailCardCell
            cell.configure(with: item)
            return cell
        }
    }
 
    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat {
        switch rows[indexPath.row] {
        case .header:     return 70
        case .image:      return 280
        case .summary:    return 118
        case .actions:    return 120
        case .detailCard: return UITableView.automaticDimension
        }
    }
 
    func tableView(_ tableView: UITableView,
                   estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 320
    }
 
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: false)
    }
 
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let sheet = sheetPresentationController,
              sheet.selectedDetentIdentifier == .medium,
              scrollView.contentOffset.y > 20 else { return }
        sheet.animateChanges {
            sheet.selectedDetentIdentifier = .large
        }
        tableView.isScrollEnabled = true
    }
}

// MARK: - Delete

extension ItemDetailSheetVC {
    func confirmDelete() {
        guard let item else { return }

        let alert = UIAlertController(
            title: "Delete Item",
            message: "Move \(item.name) to recently deleted?",
            preferredStyle: .actionSheet
        )

        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.deleteCurrentItem()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }

        present(alert, animated: true)
    }

    func deleteCurrentItem() {
        guard let item else { return }
        WardrobeStore.shared.deleteItem(id: item.id)
        NotificationCenter.default.post(name: NSNotification.Name("ItemDeleted"), object: nil)
        dismiss(animated: true)
    }
}
 
// MARK: - Toggle Favourite

extension ItemDetailSheetVC {
    func toggleFavourite() {
        guard let item = item,
              let index = WardrobeStore.shared.wardrobeItems
                .firstIndex(where: { $0.id == item.id })
        else { return }

        WardrobeStore.shared.wardrobeItems[index].isFavourite.toggle()
        WardrobeStore.shared.saveToDisk()
        self.item = WardrobeStore.shared.wardrobeItems[index]
        NotificationCenter.default.post(name: NSNotification.Name("ItemFavouriteUpdated"), object: nil)
    }
}

// MARK: - Status Picker
 
extension ItemDetailSheetVC {
 
    func showStatusPicker() {
        guard let item = item else { return }
 
        let defaultUnavailable = ["In Laundry", "Needs Repair", "Lent Out", "Borrowed"]
        let allStatuses    = WardrobeStore.shared.wardrobeItems.map { $0.status }
        let knownStatuses  = Set(["Available"] + defaultUnavailable)
        let customStatuses = Array(Set(allStatuses).subtracting(knownStatuses)).sorted()
        let allOptions     = ["Available"] + defaultUnavailable + customStatuses
 
        let alert = UIAlertController(
            title: "Change Status", message: nil, preferredStyle: .actionSheet)
 
        for option in allOptions {
            let action = UIAlertAction(title: option, style: .default) { [weak self] _ in
                self?.updateStatus(to: option)
            }
            if option != "Available" {
                action.setValue(UIColor.systemRed, forKey: "titleTextColor")
            }
            if option == item.status {
                action.setValue(true, forKey: "checked")
            }
            alert.addAction(action)
        }
 
        alert.addAction(UIAlertAction(title: "✏️ Write your own...", style: .default) { [weak self] _ in
            self?.showCustomStatusInput()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
 
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(
                x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        present(alert, animated: true)
    }
 
    func showCustomStatusInput() {
        let alert = UIAlertController(
            title: "Custom Status",
            message: "Enter your own status tag",
            preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "e.g. At the tailor"
            tf.autocapitalizationType = .sentences
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            let text = alert.textFields?.first?.text?
                .trimmingCharacters(in: .whitespaces) ?? ""
            if !text.isEmpty { self?.updateStatus(to: text) }
        })
        present(alert, animated: true)
    }
 
    func updateStatus(to newStatus: String) {
        guard let item = item,
              let index = WardrobeStore.shared.wardrobeItems
                .firstIndex(where: { $0.id == item.id })
        else { return }
 
        WardrobeStore.shared.wardrobeItems[index].status = newStatus
        WardrobeStore.shared.saveToDisk()
        self.item = WardrobeStore.shared.wardrobeItems[index]
        tableView.reloadRows(at: [IndexPath(row: 2, section: 0)], with: .automatic)
        NotificationCenter.default.post(
            name: NSNotification.Name("ItemStatusUpdated"), object: nil)
    }
}
 
// MARK: - ✅ NEW: Condition Picker
 
extension ItemDetailSheetVC {
 
    func showConditionPicker() {
        guard let item = item else { return }
 
        let conditions = ["New", "Fresh", "Used", "Worn Out"]
        let alert = UIAlertController(
            title: "Condition of Cloth", message: nil, preferredStyle: .actionSheet)
 
        for option in conditions {
            let action = UIAlertAction(title: option, style: .default) { [weak self] _ in
                self?.updateCondition(to: option)
            }
            if option == item.condition {
                action.setValue(true, forKey: "checked")
            }
            alert.addAction(action)
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
 
        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(
                x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        present(alert, animated: true)
    }
 
    func updateCondition(to newCondition: String) {
        guard let item = item,
              let index = WardrobeStore.shared.wardrobeItems
                .firstIndex(where: { $0.id == item.id })
        else { return }
 
        WardrobeStore.shared.wardrobeItems[index].condition = newCondition
        WardrobeStore.shared.saveToDisk()
        self.item = WardrobeStore.shared.wardrobeItems[index]
        // row 3 = actions cell
        tableView.reloadRows(at: [IndexPath(row: 3, section: 0)], with: .automatic)
    }
}
// MARK: - Virtual Try-On Flow

extension ItemDetailSheetVC {

    func startTryOnFlow() {
        guard let item = item else { return }

        // 1. Need a user profile photo
        guard let userImage = UserImageManager.shared.loadImage() else {
            let alert = UIAlertController(
                title: "Add Your Full-Body Photo",
                message: "Upload a clear full-body photo in Profile first so AI try-on can use your saved image.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        // 2. Load the clothing item's image
        let docURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let itemImagePath = docURL.appendingPathComponent(item.imageName).path
        guard let garmentImage = UIImage(contentsOfFile: itemImagePath)
                ?? ImageStorage.loadWardrobeImage(named: item.imageName) else {
            let alert = UIAlertController(
                title: "Image Not Found",
                message: "Could not load the clothing item image.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }

        // 3. Show loader
        let loader = UIActivityIndicatorView(style: .large)
        loader.color = .white
        loader.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loader)
        loader.startAnimating()
        NSLayoutConstraint.activate([
            loader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loader.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        let loadingLabel = UILabel()
        loadingLabel.text = "Uploading..."
        loadingLabel.textColor = .white
        loadingLabel.textAlignment = .center
        loadingLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingLabel)
        NSLayoutConstraint.activate([
            loadingLabel.topAnchor.constraint(equalTo: loader.bottomAnchor, constant: 12),
            loadingLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])

        func hideLoader() {
            loader.removeFromSuperview()
            loadingLabel.removeFromSuperview()
        }

        // 4. Upload user image
        ImageUploadManager.shared.uploadImage(userImage) { personURL in
            guard let personURL = personURL else {
                DispatchQueue.main.async { hideLoader() }
                return
            }

            // 5. Upload garment image
            ImageUploadManager.shared.uploadImage(garmentImage) { clothURL in
                guard let clothURL = clothURL else {
                    DispatchQueue.main.async { hideLoader() }
                    return
                }

                DispatchQueue.main.async {
                    loadingLabel.text = "Applying outfit..."
                }

                // 6. Call backend
                self.callTryOnBackend(
                    personURL: personURL,
                    clothURL: clothURL,
                    garmentImage: garmentImage,
                    userImage: userImage,
                    hideLoader: hideLoader,
                    updateLabel: { text in
                        DispatchQueue.main.async { loadingLabel.text = text }
                    }
                )
            }
        }
    }

    private func callTryOnBackend(
        personURL: String,
        clothURL: String,
        garmentImage: UIImage,
        userImage: UIImage,
        hideLoader: @escaping () -> Void,
        updateLabel: @escaping (String) -> Void
    ) {
        let url = URL(string: "https://virtual-tryon-backend-bihw.onrender.com/tryon")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "personURL": personURL,
            "clothURL": clothURL,
            "category": "upper_body",
            "description": "T-Shirt/Shirt"
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let urls = json["urls"] as? [String: Any],
                  let resultURL = urls["get"] as? String else {
                DispatchQueue.main.async { hideLoader() }
                return
            }

            updateLabel("Processing AI result...")
            self.pollTryOnResult(
                url: resultURL,
                garmentImage: garmentImage,
                userImage: userImage,
                hideLoader: hideLoader,
                updateLabel: updateLabel
            )
        }.resume()
    }

    private func pollTryOnResult(
        url: String,
        garmentImage: UIImage,
        userImage: UIImage,
        hideLoader: @escaping () -> Void,
        updateLabel: @escaping (String) -> Void
    ) {
        let encoded = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let requestURL = URL(string: "https://virtual-tryon-backend-bihw.onrender.com/result?url=\(encoded)")!

        URLSession.shared.dataTask(with: requestURL) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let status = json["status"] as? String else {
                DispatchQueue.main.async { hideLoader() }
                return
            }

            if status == "succeeded" {
                var imageURLString: String?
                if let outputArray = json["output"] as? [String] {
                    imageURLString = outputArray.first
                } else if let outputString = json["output"] as? String {
                    imageURLString = outputString
                }

                guard let imageURL = imageURLString, let finalURL = URL(string: imageURL) else {
                    DispatchQueue.main.async { hideLoader() }
                    return
                }

                URLSession.shared.dataTask(with: finalURL) { imgData, _, _ in
                    guard let imgData = imgData, let resultImage = UIImage(data: imgData) else {
                        DispatchQueue.main.async { hideLoader() }
                        return
                    }

                    DispatchQueue.main.async {
                        hideLoader()
                        let storyboard = UIStoryboard(name: "Main", bundle: nil)
                        let vc = storyboard.instantiateViewController(
                            withIdentifier: "TryOnViewController"
                        ) as! TryOnViewController
                        vc.resultImage = resultImage
                        vc.userTemplateImage = userImage
                        vc.garmentImage = garmentImage
                        self.presentFullSheet(vc)
                    }
                }.resume()

            } else if status == "processing" {
                DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                    self.pollTryOnResult(
                        url: url,
                        garmentImage: garmentImage,
                        userImage: userImage,
                        hideLoader: hideLoader,
                        updateLabel: updateLabel
                    )
                }
            } else {
                DispatchQueue.main.async { hideLoader() }
            }
        }.resume()
    }

    private func presentFullSheet(_ vc: UIViewController) {
        vc.modalPresentationStyle = .pageSheet
        if let sheet = vc.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(vc, animated: true)
    }
}

// MARK: - HeaderInfoCell
 
class HeaderInfoCell: UITableViewCell {
 
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    var onDeleteTapped: (() -> Void)?
    private let deleteButton = UIButton(type: .system)
 
       override func awakeFromNib() {
           super.awakeFromNib()
           backgroundColor = WardrobeTheme.background(traitCollection)
           contentView.backgroundColor = WardrobeTheme.background(traitCollection)
           selectionStyle  = .none
           nameLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
           dateLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
           nameLabel.textColor = WardrobeTheme.title(traitCollection)
           dateLabel.textColor = WardrobeTheme.subtitle(traitCollection)
           buildDeleteButtonIfNeeded()
       }

       override func layoutSubviews() {
           super.layoutSubviews()
           // Button is constrained to 38×38, so radius = 19 = perfect circle
           deleteButton.layer.cornerRadius = 19
           deleteButton.clipsToBounds = true
       }
    
       func configure(with item: ClothingItem?) {
           guard let item = item else { return }
           nameLabel.text = item.name
           let f = DateFormatter()
           f.dateStyle    = .medium
           dateLabel.text = "Added \(f.string(from: item.addedAt))"
       }

       private func buildDeleteButtonIfNeeded() {
           guard deleteButton.superview == nil else { return }

           deleteButton.translatesAutoresizingMaskIntoConstraints = false
           deleteButton.setImage(UIImage(systemName: "trash"), for: .normal)
           deleteButton.tintColor = .white
           deleteButton.backgroundColor = WardrobeTheme.destructive(traitCollection)
           deleteButton.layer.borderWidth = 1
           deleteButton.layer.borderColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.18).cgColor
           deleteButton.layer.cornerRadius = 19
           deleteButton.layer.cornerCurve = .continuous
           deleteButton.layer.masksToBounds = true
           deleteButton.clipsToBounds = true
           deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
           contentView.addSubview(deleteButton)

           NSLayoutConstraint.activate([
               deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
               deleteButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
               deleteButton.widthAnchor.constraint(equalToConstant: 38),
               deleteButton.heightAnchor.constraint(equalToConstant: 38)
           ])
       }

       @objc private func deleteTapped() {
           onDeleteTapped?()
       }
   }
 
// MARK: - ImageCell

class ImageCell: UITableViewCell {

    @IBOutlet weak var itemImageView: UIImageView!
    @IBOutlet weak var heartButton: UIButton!

    var onFavouriteTapped: (() -> Void)?
    private var isFavourite: Bool = false

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = WardrobeTheme.background(traitCollection)
        contentView.backgroundColor = WardrobeTheme.background(traitCollection)
        selectionStyle = .none

        itemImageView.contentMode = .scaleAspectFill
        itemImageView.clipsToBounds = true
        itemImageView.layer.cornerRadius = 16

        // Always visible, perfectly circular
        heartButton.clipsToBounds = true
        heartButton.layer.borderWidth = 1.5
        heartButton.layer.borderColor = WardrobeTheme.accent(traitCollection).withAlphaComponent(0.5).cgColor
        heartButton.addTarget(self, action: #selector(heartTapped), for: .touchUpInside)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        heartButton.layer.cornerRadius = heartButton.bounds.width / 2
    }

    @objc private func heartTapped() {
        isFavourite.toggle()
        updateHeartAppearance(animated: true)
        onFavouriteTapped?()
    }

    func configure(with item: ClothingItem?) {
        guard let item = item else { return }

        itemImageView.image = ImageStorage.loadWardrobeImage(named: item.imageName)
            ?? UIImage(named: "demo_outfit")

        isFavourite = item.isFavourite
        updateHeartAppearance(animated: false)
    }

    private func updateHeartAppearance(animated: Bool) {
        let accent = WardrobeTheme.accent(traitCollection)
        let symbol = isFavourite ? "heart.fill" : "heart"
        let image = UIImage(systemName: symbol)

        let apply = {
            self.heartButton.setImage(image, for: .normal)
            self.heartButton.tintColor = self.isFavourite ? .white : accent
            self.heartButton.backgroundColor = self.isFavourite
                ? accent
                : UIColor.black.withAlphaComponent(0.35)
            self.heartButton.layer.borderColor = accent.withAlphaComponent(
                self.isFavourite ? 0.0 : 0.5
            ).cgColor
            if self.isFavourite {
                self.heartButton.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
            }
        }

        if animated {
            UIView.animate(
                withDuration: 0.18,
                delay: 0,
                usingSpringWithDamping: 0.6,
                initialSpringVelocity: 0.8,
                options: [],
                animations: apply
            ) { _ in
                UIView.animate(withDuration: 0.12) {
                    self.heartButton.transform = .identity
                }
            }
        } else {
            apply()
            self.heartButton.transform = .identity
        }
    }
}
 
// MARK: - SummaryCell
 
class SummaryCell: UITableViewCell {
 
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var categoryValueLabel: UILabel!
    @IBOutlet weak var colourValueLabel: UILabel!
    @IBOutlet weak var statusValueLabel: UILabel!
 
    var onStatusTapped: (() -> Void)?
    private var didBuildModernLayout = false
    private let modernCard = UIView()
    private let categoryDisplayLabel = UILabel()
    private let colourDisplayLabel = UILabel()
    private let statusDisplayLabel = UILabel()
    private let titleRow = UIStackView()
    private let valueRow = UIStackView()
     
        override func awakeFromNib() {
            super.awakeFromNib()
            backgroundColor = WardrobeTheme.background(traitCollection)
            contentView.backgroundColor = WardrobeTheme.background(traitCollection)
            clipsToBounds = false
            contentView.clipsToBounds = false
            selectionStyle  = .none
            buildModernLayoutIfNeeded()
        }
     
        @objc private func statusTapped() { onStatusTapped?() }
     
        func configure(with item: ClothingItem?) {
            guard let item = item else { return }
            buildModernLayoutIfNeeded()
            categoryDisplayLabel.text = displayCategoryName(for: item.category)
            colourDisplayLabel.text = item.color.isEmpty ? "-" : item.color.lowercased()
     
            let st = item.status.isEmpty
                ? (item.itemIsDeleted ? "Lent Out" : "Available")
                : item.status
            statusDisplayLabel.text = st
            statusDisplayLabel.textColor = st == "Available"
                ? WardrobeTheme.success(traitCollection)
                : WardrobeTheme.destructive(traitCollection)
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            if modernCard.superview != nil {
                modernCard.layoutIfNeeded()
                applyGlassCard(modernCard, cornerRadius: 16)
            }
        }

        private func buildModernLayoutIfNeeded() {
            guard !didBuildModernLayout else { return }
            didBuildModernLayout = true
            contentView.subviews.forEach { $0.removeFromSuperview() }

            modernCard.translatesAutoresizingMaskIntoConstraints = false
            modernCard.clipsToBounds = false
            applyGlassCard(modernCard, cornerRadius: 16)
            contentView.addSubview(modernCard)

            titleRow.translatesAutoresizingMaskIntoConstraints = false
            titleRow.axis = .horizontal
            titleRow.distribution = .fillEqually
            titleRow.alignment = .center

            valueRow.translatesAutoresizingMaskIntoConstraints = false
            valueRow.axis = .horizontal
            valueRow.distribution = .fillEqually
            valueRow.alignment = .center

            let titleLabels = [
                makeSummaryTextLabel("CATEGORY", alignment: .left, size: 13, color: WardrobeTheme.subtitle(traitCollection)),
                makeSummaryTextLabel("COLOUR", alignment: .center, size: 13, color: WardrobeTheme.subtitle(traitCollection)),
                makeSummaryTextLabel("STATUS", alignment: .right, size: 13, color: WardrobeTheme.subtitle(traitCollection))
            ]

            categoryDisplayLabel.textAlignment = .left
            colourDisplayLabel.textAlignment = .center
            statusDisplayLabel.textAlignment = .right
            [categoryDisplayLabel, colourDisplayLabel, statusDisplayLabel].forEach {
                $0.font = detailFont(size: 18, weight: .regular)
                $0.textColor = WardrobeTheme.title(traitCollection)
            }

            titleLabels.forEach { titleRow.addArrangedSubview($0) }
            [categoryDisplayLabel, colourDisplayLabel, statusDisplayLabel].forEach { valueRow.addArrangedSubview($0) }

            let stack = UIStackView(arrangedSubviews: [titleRow, valueRow])
            stack.translatesAutoresizingMaskIntoConstraints = false
            stack.axis = .vertical
            stack.spacing = 12
            modernCard.addSubview(stack)

            let tap = UITapGestureRecognizer(target: self, action: #selector(statusTapped))
            statusDisplayLabel.isUserInteractionEnabled = true
            statusDisplayLabel.addGestureRecognizer(tap)

            NSLayoutConstraint.activate([
                modernCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
                modernCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
                modernCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
                modernCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
                stack.leadingAnchor.constraint(equalTo: modernCard.leadingAnchor, constant: 18),
                stack.trailingAnchor.constraint(equalTo: modernCard.trailingAnchor, constant: -18),
                stack.topAnchor.constraint(equalTo: modernCard.topAnchor, constant: 18),
                stack.bottomAnchor.constraint(equalTo: modernCard.bottomAnchor, constant: -18)
            ])
        }

        private func makeSummaryTextLabel(_ text: String,
                                          alignment: NSTextAlignment,
                                          size: CGFloat,
                                          color: UIColor) -> UILabel {
            let label = UILabel()
            label.text = text
            label.font = detailFont(size: size, weight: .regular)
            label.textColor = color
            label.textAlignment = alignment
            return label
        }
    }
 
// MARK: - ActionsCell
// No outlets needed — buttons are just visual in storyboard
// Wire IBActions here if you want Style/Try/Create to do something
 
class ActionsCell: UITableViewCell {
 
    @IBOutlet weak var styleButton: UIButton!
    @IBOutlet weak var tryButton: UIButton!
    @IBOutlet weak var conditionButton: UIButton!  // this is the 3rd button (was "Create")
 
    var onConditionTapped: (() -> Void)?
    var onTryTapped: (() -> Void)?
    var onStyleTapped: (() -> Void)?
    private var didBuildModernLayout = false
 
    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = WardrobeTheme.background(traitCollection)
        contentView.backgroundColor = WardrobeTheme.background(traitCollection)
        selectionStyle  = .none
        buildModernLayoutIfNeeded()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        [styleButton, tryButton, conditionButton].forEach { button in
            button?.layer.cornerRadius = 16
            button?.layer.cornerCurve = .continuous
            if let button {
                applyGlassCard(button, cornerRadius: 16)
            }
        }
    }
 
    @objc private func conditionTapped() { onConditionTapped?() }
    @objc private func tryTapped() { onTryTapped?() }
    @objc private func styleTapped() { onStyleTapped?() }
 
    func configure(with item: ClothingItem?) {
        buildModernLayoutIfNeeded()
        guard let item = item else { return }
        applyActionTitle(styleButton, title: "Style", subtitle: "an outfit")
        applyActionTitle(tryButton, title: "Try", subtitle: "on yourself")
        applyActionTitle(conditionButton, title: "Condition", subtitle: item.condition.isEmpty ? "New" : item.condition)
    }

    private func buildModernLayoutIfNeeded() {
        guard !didBuildModernLayout else { return }
        didBuildModernLayout = true
        contentView.subviews.forEach { $0.removeFromSuperview() }

        let style = makeActionButton()
        let tryOn = makeActionButton()
        let create = makeActionButton()
        styleButton = style
        tryButton = tryOn
        conditionButton = create
        conditionButton.addTarget(self, action: #selector(conditionTapped), for: .touchUpInside)
        tryButton.addTarget(self, action: #selector(tryTapped), for: .touchUpInside)
        styleButton.addTarget(self, action: #selector(styleTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [style, tryOn, create])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 12
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -18)
        ])
    }

    private func makeActionButton() -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.clipsToBounds = false
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        applyGlassCard(button, cornerRadius: 16)
        return button
    }

    private func applyActionTitle(_ button: UIButton, title: String, subtitle: String) {
        let attributed = NSMutableAttributedString(
            string: "\(title)\n",
            attributes: [
                .foregroundColor: WardrobeTheme.accent(traitCollection),
                .font: detailFont(size: 17, weight: .regular)
            ])
        attributed.append(NSAttributedString(
            string: subtitle,
            attributes: [
                .foregroundColor: WardrobeTheme.title(traitCollection),
                .font: detailFont(size: 14, weight: .regular)
            ]))
        button.setAttributedTitle(attributed, for: .normal)
    }
}
 
// MARK: - DetailCardCell
 
class DetailCardCell: UITableViewCell {
 
    @IBOutlet weak var cardView: UIView!
 
    // Product Description
    @IBOutlet weak var brandValueLabel: UILabel!
 
    // Style Detail
    @IBOutlet weak var fitValueLabel: UILabel!
    @IBOutlet weak var occasionValueLabel: UILabel!
 
    // Material
    @IBOutlet weak var fabricValueLabel: UILabel!
    private var didBuildModernLayout = false
    private let modernCard = UIView()
 
    override func awakeFromNib() {
           super.awakeFromNib()
           backgroundColor = WardrobeTheme.background(traitCollection)
           contentView.backgroundColor = WardrobeTheme.background(traitCollection)
           selectionStyle  = .none
       }

       override func layoutSubviews() {
           super.layoutSubviews()
           if modernCard.superview != nil {
               applyGlassCard(modernCard, cornerRadius: 16)
           }
       }
    
       func configure(with item: ClothingItem?) {
           guard let item = item else { return }
           buildModernLayout(item: item)
       }

       private func buildModernLayout(item: ClothingItem) {
           contentView.subviews.forEach { $0.removeFromSuperview() }

           modernCard.translatesAutoresizingMaskIntoConstraints = false
           modernCard.clipsToBounds = false
           applyGlassCard(modernCard, cornerRadius: 16)
           contentView.addSubview(modernCard)

           let stack = UIStackView()
           stack.translatesAutoresizingMaskIntoConstraints = false
           stack.axis = .vertical
           stack.spacing = 0
           modernCard.addSubview(stack)

           stack.addArrangedSubview(sectionHeader("PRODUCT DESCRIPTION", style: .main))
           stack.addArrangedSubview(detailRow(title: "Brand", value: item.brand.isEmpty ? "-" : item.brand))
           stack.addArrangedSubview(divider())
           stack.addArrangedSubview(sectionHeader("STYLE DETAIL", style: .sub))
           stack.addArrangedSubview(detailRow(title: "Fit", value: item.fit.isEmpty ? "-" : item.fit))
           stack.addArrangedSubview(detailRow(title: "Occasion", value: item.occasion.isEmpty ? "-" : item.occasion))
           stack.addArrangedSubview(divider())
           stack.addArrangedSubview(sectionHeader("MATERIAL", style: .sub))
           stack.addArrangedSubview(detailRow(title: "Fabric", value: item.fabric.isEmpty ? "-" : item.fabric))

           NSLayoutConstraint.activate([
               modernCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
               modernCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
               modernCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
               modernCard.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20),
               stack.leadingAnchor.constraint(equalTo: modernCard.leadingAnchor),
               stack.trailingAnchor.constraint(equalTo: modernCard.trailingAnchor),
               stack.topAnchor.constraint(equalTo: modernCard.topAnchor, constant: 18),
               stack.bottomAnchor.constraint(equalTo: modernCard.bottomAnchor, constant: -18)
           ])
       }

       private enum SectionHeaderStyle {
           case main
           case sub
       }

       private func sectionHeader(_ text: String, style: SectionHeaderStyle) -> UILabel {
           let label = InsetLabel()
           label.contentInsets = UIEdgeInsets(top: 0, left: 26, bottom: 0, right: 26)
           label.text = text
           label.font = style == .main
               ? detailFont(size: 15, weight: .medium)
               : detailFont(size: 13, weight: .medium)
           label.textColor = WardrobeTheme.title(traitCollection)
           label.letterSpacing = style == .main ? 1.0 : 1.4
           label.translatesAutoresizingMaskIntoConstraints = false
           label.heightAnchor.constraint(equalToConstant: style == .main ? 38 : 34).isActive = true
           return label
       }

       private func detailRow(title: String, value: String) -> UIView {
           let titleLabel = UILabel()
           titleLabel.text = title
           titleLabel.font = detailFont(size: 17, weight: .regular)
           titleLabel.textColor = WardrobeTheme.subtitle(traitCollection)

           let valueLabel = UILabel()
           valueLabel.text = value
           valueLabel.font = detailFont(size: 17, weight: .regular)
           valueLabel.textColor = WardrobeTheme.title(traitCollection)
           valueLabel.textAlignment = .right
           valueLabel.numberOfLines = 1
           valueLabel.adjustsFontSizeToFitWidth = true
           valueLabel.minimumScaleFactor = 0.82

           let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
           stack.axis = .horizontal
           stack.alignment = .center
           stack.distribution = .fillEqually
           stack.layoutMargins = UIEdgeInsets(top: 0, left: 26, bottom: 0, right: 26)
           stack.isLayoutMarginsRelativeArrangement = true
           stack.translatesAutoresizingMaskIntoConstraints = false
           stack.heightAnchor.constraint(equalToConstant: 42).isActive = true
           return stack
       }

       private func divider() -> UIView {
           let separator = UIView()
           separator.backgroundColor = WardrobeTheme.cardBorder(traitCollection).withAlphaComponent(0.2)
           separator.translatesAutoresizingMaskIntoConstraints = false
           separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
           return separator
       }

   }

private func displayCategoryName(for category: CategoryType) -> String {
    switch category {
    case .upper: return "Upper"
    case .bottoms: return "Bottoms"
    case .dresses: return "Dresses"
    case .outerwear: return "Outerwear"
    case .shoes: return "Shoes"
    case .accessories: return "Accessories"
    case .outfit: return "Outfit"
    }
}

private func detailFont(size: CGFloat, weight: UIFont.Weight) -> UIFont {
    let name: String
    switch weight {
    case .bold, .semibold, .heavy, .black:
        name = "Roboto-Bold"
    case .medium:
        name = "Roboto-Medium"
    default:
        name = "Roboto-Regular"
    }
    return UIFont(name: name, size: size) ?? UIFont.systemFont(ofSize: size, weight: weight)
}

private extension UILabel {
    var letterSpacing: CGFloat {
        get { 0 }
        set {
            guard let text else { return }
            attributedText = NSAttributedString(
                string: text,
                attributes: [
                    .kern: newValue,
                    .font: font as Any,
                    .foregroundColor: textColor as Any
                ]
            )
        }
    }
}

private final class InsetLabel: UILabel {
    var contentInsets: UIEdgeInsets = .zero

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }
}
