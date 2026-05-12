////
//  StyleViewController.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 09/02/26.
//

import UIKit

class StyleViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    var loader: UIActivityIndicatorView?
    var loadingLabel: UILabel?
    var selectedGarmentImage: UIImage?
    @IBOutlet weak var collectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()
        configureCollectionView()
       
    }
    private func setupProfileButton() {
        let profileButton = UIBarButtonItem(
            image: UIImage(systemName: "person.circle"),
            style: .plain,
            target: self,
            action: #selector(profileTapped)
        )
        
        profileButton.tintColor = .label
        navigationItem.rightBarButtonItem = profileButton
    }
    @objc private func profileTapped() {
        let vc = ProfileViewController()
        let nav = UINavigationController(rootViewController: vc)
        
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        applyTransparentTabBarAppearance()
        collectionView.reloadData()
        
        if let sheet = self.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 24
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func configureCollectionView() {
           collectionView.dataSource = self
           collectionView.delegate = self
           collectionView.backgroundColor = UIColor(red: 0.01, green: 0.01, blue: 0.04, alpha: 1)
           collectionView.contentInsetAdjustmentBehavior = .automatic

           if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
               layout.scrollDirection = .vertical
               layout.minimumLineSpacing = 0
               layout.estimatedItemSize = .zero
           }

           // Header
           collectionView.register(
               GreetingHeaderView.self,
               forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
               withReuseIdentifier: GreetingHeaderView.reuseIdentifier
           )

           // Style Actions Cell
        collectionView.register(
            UINib(nibName: "StyleActionCell", bundle: nil),
            forCellWithReuseIdentifier: StyleActionCell.reuseIdentifier
        )
        
        collectionView.register(
            PlannerContainerCell.self,
            forCellWithReuseIdentifier: PlannerContainerCell.reuseIdentifier
        )
        collectionView.register(
            StyleSectionHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: StyleSectionHeaderView.reuseIdentifier
        )
        collectionView.register(
            UINib(nibName: "UpcomingEventCell", bundle: nil),
            forCellWithReuseIdentifier: UpcomingEventCell.reuseIdentifier
        )
           collectionView.register(
            CurrentTrendsContainerCell.self,
            forCellWithReuseIdentifier: CurrentTrendsContainerCell.reuseIdentifier
        )
       }

    private func applyTransparentTabBarAppearance() {
        guard let tabBar = tabBarController?.tabBar else { return }
        tabBar.isTranslucent = true
        tabBar.backgroundColor = .clear
        tabBar.barTintColor = .clear

        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = .clear
        appearance.shadowColor = .clear
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }
    
}
extension StyleViewController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        print("EVENT COUNT:", EventManager.shared.events.count)
        return StyleSection.allCases.count
        
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        
        guard let sectionType = StyleSection(rawValue: section) else { return 0 }
        
        switch sectionType {
        case .greeting:
            return 0
        case .styleActions:
            return 2
        case .planner:
            return 1
        case .upcomingEvents:
            let events = EventManager.shared.events
            return events.isEmpty ? 1 : events.count
        }
        
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        
        guard let section = StyleSection(rawValue: indexPath.section) else {
            return UICollectionViewCell()
        }
        
        switch section {
            
        case .greeting:
            return UICollectionViewCell()

        case .styleActions:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: StyleActionCell.reuseIdentifier,
                for: indexPath
            ) as! StyleActionCell
            
            if indexPath.item == 0 {
                cell.configure(
                    title: "Generate",
                    subtitle: "with AI",
                    icon: "sparkles",
                    artworkName: "style_ai_hoodie"
                )
            } else {
                cell.configure(
                    title: "Virtual Trial",
                    subtitle: "Room",
                    icon: "person.crop.rectangle",
                    artworkName: "style_tryon_mannequin"
                )
            }
            return cell
            
        case .planner:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: PlannerContainerCell.reuseIdentifier,
                for: indexPath
            ) as! PlannerContainerCell

            cell.onDateSelected = { [weak self] selectedDate in
                guard let self = self else { return }

                let storyboard = UIStoryboard(name: "Main", bundle: nil)

                let vc = storyboard.instantiateViewController(
                    withIdentifier: "PlanOutfitViewController"
                ) as! PlanOutfitViewController

                vc.selectedDate = selectedDate

                self.navigationController?.pushViewController(vc, animated: true)
            }

            return cell
            
        case .upcomingEvents:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: UpcomingEventCell.reuseIdentifier,
                for: indexPath
            ) as! UpcomingEventCell

            let events = EventManager.shared.events

            if events.isEmpty {
                cell.configureEmptyState()
            } else {
                let event = events[indexPath.item]
                cell.configure(event: event)
            }

            return cell
            
        }
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {

        guard kind == UICollectionView.elementKindSectionHeader,
              let section = StyleSection(rawValue: indexPath.section) else {
            return UICollectionReusableView()
        }

        switch section {

        case .greeting:
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: GreetingHeaderView.reuseIdentifier,
                for: indexPath
            ) as! GreetingHeaderView

            header.refreshProfileImage()
            header.onProfileTapped = { [weak self] in
                guard let self = self else { return }

                let vc = ProfileViewController()
                self.navigationController?.pushViewController(vc, animated: true)
            
            }

            return header

        case .styleActions:
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: StyleSectionHeaderView.reuseIdentifier,
                for: indexPath
            ) as! StyleSectionHeaderView

            header.configure(title: "Style Outfits")
            return header

        case .planner:
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: StyleSectionHeaderView.reuseIdentifier,
                for: indexPath
            ) as! StyleSectionHeaderView

            header.configure(
                title: "Plan Outfits",
                subtitle: "Mark an event to plan your outfit"
            )
            return header
            
        case .upcomingEvents:
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: StyleSectionHeaderView.reuseIdentifier,
                for: indexPath
            ) as! StyleSectionHeaderView

            header.configure(title: "Upcoming Events")
            return header
            
        }

    }

    
}
    
extension StyleViewController: UICollectionViewDelegateFlowLayout {
    
    // MARK: - Item Size
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        
        guard let section = StyleSection(rawValue: indexPath.section) else {
            return .zero
        }
        
        switch section {
            
        case .greeting:
            return .zero

        case .styleActions:
            let totalPadding: CGFloat = 16 + 16 + 16
            let width = (collectionView.bounds.width - totalPadding) / 2
            return CGSize(width: width, height: 100)
            
        case .planner:
            return CGSize(
                width: collectionView.bounds.width,
                height: 148
            )
            
        case .upcomingEvents:
            return CGSize(
                width: collectionView.bounds.width - 32,
                height: 96
            )
            
        }
    }
    
    // MARK: - Section Insets
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        
        guard let sectionType = StyleSection(rawValue: section) else {
            return .zero
        }
        
        switch sectionType {
            
        case .greeting:
            return .zero

        case .styleActions:
            return UIEdgeInsets(top: 10, left: 16, bottom: 18, right: 16)
            
        case .planner:
            // Important: planner manages its own layout
            return UIEdgeInsets(top: 0, left: 0, bottom: 16, right: 0)
            
        case .upcomingEvents:
            return UIEdgeInsets(top: 8, left: 16, bottom: 34, right: 16)
            
        }
    }
    
    // MARK: - Spacing
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        return 16
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        guard let sectionType = StyleSection(rawValue: section) else {
            return 0
        }

        switch sectionType {
        case .upcomingEvents:
            return 12
        case .styleActions:
            return 16
        default:
            return 0
        }
    }
    
    // MARK: - Header Sizes
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        
        guard let sectionType = StyleSection(rawValue: section) else {
            return .zero
        }
        
        switch sectionType {
            
        case .greeting:
            return CGSize(width: collectionView.bounds.width, height: 158)
            
        case .styleActions:
            return CGSize(width: collectionView.bounds.width, height: 48)
            
        case .planner:
            return CGSize(width: collectionView.bounds.width, height: 58)
            
        case .upcomingEvents:
            return CGSize(width: collectionView.bounds.width, height: 50)
            
        }
    }
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        guard let section = StyleSection(rawValue: indexPath.section) else { return }

        if section == .styleActions && indexPath.item == 0 {

            let storyboard = UIStoryboard(name: "Main", bundle: nil)

            let vc = storyboard.instantiateViewController(
                withIdentifier: "PreferenceViewController"
            ) as! PreferenceViewController

            let nav = UINavigationController(rootViewController: vc)

            nav.modalPresentationStyle = .fullScreen   // 🔥 better UX

            present(nav, animated: true)
        } else if section == .styleActions && indexPath.item == 1 {
            startVirtualTrialRoomFlow()
        }
    }
//    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
//        if segue.identifier == "goToPreferences" {
//            segue.destination.modalPresentationStyle = .fullScreen
//        }
//    }
}

private extension StyleViewController {
    func startVirtualTrialRoomFlow() {
        guard UserImageManager.shared.hasSavedImage() else {
            showMissingProfilePhotoPrompt()
            return
        }

        showVirtualTrialPhotoPicker()
    }

    func showVirtualTrialPhotoPicker() {
        let alert = UIAlertController(
            title: "Virtual Trial Room",
            // ✅ Updated message with guidance
            message: "Tips for best results:\n☀️ Good lighting — bright, even light\n📐 Hold phone straight\n👕 Lay the item flat or hang it fully\n🖼 Entire clothing must be in frame",
            preferredStyle: .actionSheet
        )

        alert.addAction(UIAlertAction(title: "Camera", style: .default) { [weak self] _ in
            self?.openTrialImagePicker(sourceType: .camera)
        })
        alert.addAction(UIAlertAction(title: "Gallery", style: .default) { [weak self] _ in
            self?.openTrialImagePicker(sourceType: .photoLibrary)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        present(alert, animated: true)
    }

    func showMissingProfilePhotoPrompt() {
        let alert = UIAlertController(
            title: "Add Your Full-Body Photo",
            message: "Upload a clear full-body photo in Profile first so the try-on screen can use your saved image.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Add Photo", style: .default) { [weak self] _ in
            self?.openProfileForPhotoSetup()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(alert, animated: true)
    }

    func openProfileForPhotoSetup() {
        let vc = ProfileViewController()

        if let navigationController {
            navigationController.pushViewController(vc, animated: true)
        } else {
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .fullScreen
            present(nav, animated: true)
        }
    }

    func openTrialImagePicker(sourceType: UIImagePickerController.SourceType) {
        if sourceType == .camera {
            // ✅ Use your custom CameraViewController so Vision + lighting overlay works
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            guard let cameraVC = storyboard.instantiateViewController(
                withIdentifier: "CameraViewController") as? CameraViewController else {
                // fallback to picker if storyboard ID not found
                openWithPicker(sourceType: sourceType)
                return
            }
            cameraVC.cameraMode = .virtualTry
            cameraVC.onImageCaptured = { [weak self] image in
                DispatchQueue.main.async {
                    self?.startTryOnFlow(garmentImage: image)
                }
            }
            navigationController?.pushViewController(cameraVC, animated: true)
        } else {
            // Gallery — picker is fine, no camera needed
            openWithPicker(sourceType: sourceType)
        }
    }

    private func openWithPicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = self
        present(picker, animated: true)
    }

    
}

extension StyleViewController {
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.originalImage] as? UIImage else { return }
        picker.dismiss(animated: true) {
            self.startTryOnFlow(garmentImage: image)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
}

// MARK: - 🔥 AI TRY-ON FLOW

private extension StyleViewController {

    func startTryOnFlow(garmentImage: UIImage) {

        print("🔥 TRY ON START")
        self.selectedGarmentImage = garmentImage

        guard let userImage = UserImageManager.shared.loadImage() else {
            print("❌ user image missing")
            return
        }

        showLoader()
        updateLoadingText("Uploading images...")

        // upload user
        ImageUploadManager.shared.uploadImage(userImage) { personURL in

            guard let personURL = personURL else {
                print("❌ person upload fail")
                return
            }

            // upload garment
            ImageUploadManager.shared.uploadImage(garmentImage) { clothURL in

                guard let clothURL = clothURL else {
                    print("❌ garment upload fail")
                    return
                }

                print("🔥 URLs READY")

                DispatchQueue.main.async {
                    self.updateLoadingText("Applying AI Try-On...")
                    self.callBackend(personURL: personURL, clothURL: clothURL)
                }
            }
        }
    }
}

// MARK: - Loader

private extension StyleViewController {

    func showLoader() {
        loader = UIActivityIndicatorView(style: .large)
        loader?.center = view.center
        loader?.startAnimating()

        loadingLabel = UILabel(
            frame: CGRect(
                x: 0,
                y: view.center.y + 40,
                width: view.bounds.width,
                height: 30
            )
        )
        loadingLabel?.textAlignment = .center
        loadingLabel?.textColor = .white
        loadingLabel?.text = "Processing..."

        if let loader = loader, let label = loadingLabel {
            view.addSubview(loader)
            view.addSubview(label)
        }
    }

    func hideLoader() {
        loader?.stopAnimating()
        loader?.removeFromSuperview()
        loadingLabel?.removeFromSuperview()
    }

    func updateLoadingText(_ text: String) {
        DispatchQueue.main.async {
            self.loadingLabel?.text = text
        }
    }
}

// MARK: - Backend API

private extension StyleViewController {

    func callBackend(personURL: String, clothURL: String) {

        print("🚀 CALLING BACKEND")

        let url = URL(string: "https://virtual-tryon-backend-bihw.onrender.com/tryon")!   // ✅ FIXED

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

        URLSession.shared.dataTask(with: request) { data, _, error in

            if let error = error {
                print("❌ ERROR:", error.localizedDescription)
                DispatchQueue.main.async { self.hideLoader() }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    self.hideLoader()
                    print("❌ No data from API")
                }
                return
            }

            print("📦 RESPONSE:", String(data: data, encoding: .utf8) ?? "nil")

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let urls = json["urls"] as? [String: Any],
               let resultURL = urls["get"] as? String {

                DispatchQueue.main.async {
                    self.updateLoadingText("Processing AI result...")
                }

                self.pollResult(url: resultURL)

            } else {
                DispatchQueue.main.async {
                    self.hideLoader()
                    print("❌ API response invalid")
                }
            }

        }.resume()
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

    func pollResult(url: String) {

        let encoded = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let requestURL = URL(string: "https://virtual-tryon-backend-bihw.onrender.com/result?url=\(encoded)")!

        URLSession.shared.dataTask(with: requestURL) { data, _, _ in

            guard let data = data else {
                DispatchQueue.main.async {
                    self.hideLoader()
                    print("❌ No data in pollResult")
                }
                return
            }

            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {

                guard let status = json["status"] as? String else {
                    DispatchQueue.main.async { self.hideLoader() }
                    return
                }

                print("⏳ STATUS:", status)

                // ✅ SUCCESS
                if status == "succeeded" {

                    var imageURLString: String?

                    if let arr = json["output"] as? [String] {
                        imageURLString = arr.first
                    } else if let str = json["output"] as? String {
                        imageURLString = str
                    }

                    guard let imageURL = imageURLString,
                          let finalURL = URL(string: imageURL) else {
                        print("❌ INVALID OUTPUT")
                        return
                    }

                    print("🔥 FINAL IMAGE URL:", imageURL)

                    URLSession.shared.dataTask(with: finalURL) { data, _, _ in

                        guard let data = data,
                              let image = UIImage(data: data) else {
                            print("❌ image download fail")
                            return
                        }

                        DispatchQueue.main.async {

                            print("🚀 OPENING TRYON SCREEN")

                            self.hideLoader()   // ✅ IMPORTANT FIX

                            let storyboard = UIStoryboard(name: "Main", bundle: nil)
                            let vc = storyboard.instantiateViewController(
                                withIdentifier: "TryOnViewController"
                            ) as! TryOnViewController

                            vc.resultImage = image
                            vc.userTemplateImage = UserImageManager.shared.loadImage()
                            vc.garmentImage = self.selectedGarmentImage
                            // ✅ EXACT SAME LIKE YOUR WORKING FLOW
                            self.presentFullSheet(vc)
                        }

                    }.resume()
                }

                // ⏳ PROCESSING
                else if status == "processing" {

                    DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                        self.pollResult(url: url)
                    }
                }

                // ❌ FAILED
                else {
                    DispatchQueue.main.async {
                        self.hideLoader()
                        print("❌ Try-on failed")
                    }
                }
            }

        }.resume()
    }
}
