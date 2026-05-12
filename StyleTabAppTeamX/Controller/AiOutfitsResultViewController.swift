import UIKit

final class AIOutfitResultViewController: UIViewController {
    
    var loadingLabel: UILabel?
    
    var loader: UIActivityIndicatorView?

@IBOutlet weak var collectionView: UICollectionView!

        // MARK: - Data
        private var currentIndex = 0
        private var generatedOutfits: [[ClothingItem]] = []

        enum Item {
            case image
            case button(String)
            case secondaryButton(String)
        }

        private let items: [Item] = [
            .image,
            .button("Try on Yourself"),
            .secondaryButton("Save Outfit")
        ]

        // MARK: - Lifecycle

        override func viewDidLoad() {
            super.viewDidLoad()

            view.backgroundColor = .black

            setupCollection()
            setupLayout()

            generateOutfits()   // MAIN CALL
        }

        // MARK: - Setup

        private func setupCollection() {
            collectionView.delegate = self
            collectionView.dataSource = self
            collectionView.backgroundColor = .black

            collectionView.register(
                UINib(nibName: "OutfitImageCell", bundle: nil),
                forCellWithReuseIdentifier: "OutfitImageCell"
            )

            collectionView.register(
                UINib(nibName: "PrimaryButtonCell", bundle: nil),
                forCellWithReuseIdentifier: "PrimaryButtonCell"
            )

            navigationItem.leftBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .close,
                target: self,
                action: #selector(closeAllScreens)
            )
        }

        private func setupLayout() {
            let layout = UICollectionViewFlowLayout()
            layout.minimumLineSpacing = 20
            layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)

            collectionView.collectionViewLayout = layout
        }

        private func updateTitle() {
            let total = generatedOutfits.count
            let current = currentIndex + 1
            title = "\(current) of \(total)"
        }

        // MARK: - AI GENERATION

        private func generateOutfits() {

            let wardrobe = WardrobeStore.shared.getAllItems()

            let combos = OutfitGenerator.generate(from: wardrobe)

            generatedOutfits = combos.map { combo in

                var items: [ClothingItem] = []

                // SAFE unwrap
                if let upper = combo.upper {
                    items.append(upper)
                }

                if let bottom = combo.bottom {
                    items.append(bottom)
                }

                if let shoes = combo.shoes {
                    items.append(shoes)
                }

                return items
            }

            // safety fallback
            if generatedOutfits.isEmpty {
                generatedOutfits = []
            }

            currentIndex = 0
            updateTitle()
            collectionView.reloadData()
        }

        // MARK: - Actions

        @objc func closeAllScreens() {
            dismiss(animated: true)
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

    // MARK: - CollectionView

    extension AIOutfitResultViewController: UICollectionViewDataSource,
                                           UICollectionViewDelegate,
                                           UICollectionViewDelegateFlowLayout {

        func collectionView(_ collectionView: UICollectionView,
                            numberOfItemsInSection section: Int) -> Int {
            return items.count
        }

        func collectionView(_ collectionView: UICollectionView,
                            cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

            switch items[indexPath.item] {

            //  IMAGE CELL
            case .image:

                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "OutfitImageCell",
                    for: indexPath
                ) as! OutfitImageCell

                let outfitItems = generatedOutfits.isEmpty
                    ? []
                    : generatedOutfits[currentIndex]

                cell.configure(
                    clothingItems: outfitItems,
                    currentIndex: currentIndex,
                    total: generatedOutfits.count
                )

                //  NEXT
                cell.onNext = { [weak self] in
                    guard let self = self else { return }

                    if self.currentIndex < self.generatedOutfits.count - 1 {
                        self.currentIndex += 1
                        self.updateTitle()

                        self.collectionView.reloadItems(
                            at: [IndexPath(item: 0, section: 0)]
                        )
                    }
                }

                //  PREV
                cell.onPrev = { [weak self] in
                    guard let self = self else { return }

                    if self.currentIndex > 0 {
                        self.currentIndex -= 1
                        self.updateTitle()

                        self.collectionView.reloadItems(
                            at: [IndexPath(item: 0, section: 0)]
                        )
                    }
                }

                return cell

            //  TRY ON
            case .button(let title):

                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "PrimaryButtonCell",
                    for: indexPath
                ) as! PrimaryButtonCell

                cell.configure(title: title, style: .primary)

                cell.onTap = { [weak self] in
                    guard let self = self else { return }

                    self.startTryOnFlow()
                }

                return cell

            // SAVE
            case .secondaryButton(let title):

                let cell = collectionView.dequeueReusableCell(
                    withReuseIdentifier: "PrimaryButtonCell",
                    for: indexPath
                ) as! PrimaryButtonCell

                cell.configure(title: title, style: .secondary)

                cell.onTap = { [weak self] in
                    self?.closeToStyleTab()
                }

                return cell
            }
        }

        private func closeToStyleTab() {
            let tabBarController = view.window?.rootViewController?.findTabBarController()
            tabBarController?.selectedIndex = 0

            dismiss(animated: true) {
                tabBarController?.selectedViewController?.dismiss(animated: false)
                if let nav = tabBarController?.selectedViewController as? UINavigationController {
                    nav.popToRootViewController(animated: false)
                }
            }
        }
        
//        func startTryOnFlow() {
//
//            print(" TRY ON START")
//
//            guard let userImage = UserImageManager.shared.loadImage() else {
//                presentMissingProfilePhotoPrompt()
//                return
//            }
//
//            //  OUTFIT IMAGE (REAL GENERATED ONE)
//            guard let outfitImage = generateCombinedOutfitImage() else {
//                print(" outfit image fail")
//                return
//            }
//            showLoader()  //  ADD THIS
//            updateLoadingText("Uploading outfit...")
//
//
//            print(" Uploading...")
//
//            // upload user
//            ImageUploadManager.shared.uploadImage(userImage) { personURL in
//
//                guard let personURL = personURL else {
//                    DispatchQueue.main.async {
//                        self.hideLoader()
//                    }
//                    print(" person upload fail")
//                    return
//                }
//
//                // upload outfit
//                ImageUploadManager.shared.uploadImage(outfitImage) { clothURL in
//
//                    guard let clothURL = clothURL else {
//                        DispatchQueue.main.async {
//                            self.hideLoader()
//                        }
//                        print(" cloth upload fail")
//                        return
//                    }
//
//                    print(" URLs READY")
//
//                    DispatchQueue.main.async {
//                        self.updateLoadingText("Generating AI try-on...")   /
//                        self.callBackend(personURL: personURL, clothURL: clothURL)
//                    }
//                }
//            }
//        }

        
        func startTryOnFlow() {

            print("🔥 TRY ON START")

            // USER IMAGE
            guard let userImage = UserImageManager.shared.loadImage() else {
                presentMissingProfilePhotoPrompt()
                return
            }

            //  (upper body)
            let outfit = generatedOutfits[currentIndex]

            guard let shirtItem = outfit.first(where: { $0.category == .upper }) else {
                print(" shirt not found")
                return
            }

            guard let shirtImage = loadImage(from: shirtItem.imageName) else {
                print(" shirt image load fail")
                return
            }

            showLoader()
            updateLoadingText("Uploading shirt...")

            print(" Uploading...")

            // upload user
            ImageUploadManager.shared.uploadImage(userImage) { personURL in

                guard let personURL = personURL else {
                    print(" person upload fail")
                    return
                }

                // upload shirt
                ImageUploadManager.shared.uploadImage(shirtImage) { clothURL in

                    guard let clothURL = clothURL else {
                        print(" shirt upload fail")
                        return
                    }

                    print(" URLs READY")

                    DispatchQueue.main.async {
                        self.updateLoadingText("Applying shirt...")
                        self.callBackend(personURL: personURL, clothURL: clothURL)
                    }
                }
            }
        }
        
    
        func downloadFinalImage(url: String) {

            guard let finalURL = URL(string: url) else { return }

            URLSession.shared.dataTask(with: finalURL) { data, _, _ in

                guard let data = data,
                      let image = UIImage(data: data) else { return }

                DispatchQueue.main.async {

                    self.hideLoader()

                    let storyboard = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyboard.instantiateViewController(
                        withIdentifier: "TryOnViewController"
                    ) as! TryOnViewController

                    vc.resultImage = image
                    vc.userTemplateImage = UserImageManager.shared.loadImage()
                    vc.garmentImage = self.generateCombinedOutfitImage()

                    self.presentFullSheet(vc)
                }

            }.resume()
        }
        
        func loadImage(from fileName: String) -> UIImage? {

            let docURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let fullURL = docURL.appendingPathComponent(fileName)

            return UIImage(contentsOfFile: fullURL.path)
        }
        
        

        func showLoader() {

            loader = UIActivityIndicatorView(style: .large)
            loader?.center = view.center
            loader?.startAnimating()

            loadingLabel = UILabel(frame: CGRect(x: 0, y: view.center.y + 40, width: view.bounds.width, height: 30))
            loadingLabel?.textAlignment = .center
            loadingLabel?.textColor = .white
            loadingLabel?.text = "Styling your outfit..."

            view.addSubview(loader!)
            view.addSubview(loadingLabel!)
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
        

        func generateCombinedOutfitImage() -> UIImage? {

            let items = generatedOutfits[currentIndex]

            let canvasWidth: CGFloat = 512
            let canvasHeight: CGFloat = 900

            UIGraphicsBeginImageContextWithOptions(CGSize(width: canvasWidth, height: canvasHeight), true, 1.0)

            UIColor.white.setFill()
            UIRectFill(CGRect(x: 0, y: 0, width: canvasWidth, height: canvasHeight))

            let itemHeight: CGFloat = 180
            let spacing: CGFloat = 30

            var currentY: CGFloat = 40

            for item in items {

                let fileName = item.imageName

                let documentURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let fullURL = documentURL.appendingPathComponent(fileName)

                if let img = UIImage(contentsOfFile: fullURL.path) {

                    img.draw(in: CGRect(
                        x: 80,
                        y: currentY,
                        width: 350,
                        height: itemHeight
                    ))

                    currentY += itemHeight + spacing

                } else {
                    print("❌ IMAGE NOT FOUND:", fileName)
                }
            }

            let finalImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            print("✅ COMBINED IMAGE CREATED (FIXED)")

            return finalImage
        }
        
        func callBackend(personURL: String, clothURL: String) {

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

                guard let data = data else {
                    DispatchQueue.main.async {
                        self.hideLoader()
                        print("❌ No data from API")
                    }
                    return
                }

                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let urls = json["urls"] as? [String: Any],
                   let resultURL = urls["get"] as? String {

                    print("⏳ Polling...")
                    
                    DispatchQueue.main.async {
                        self.updateLoadingText("Processing AI result...")
                    }


                    self.pollResult(url: resultURL)
                }
                else {
                    DispatchQueue.main.async {
                        self.hideLoader()
                        print("❌ API response invalid")
                    }
                }

            }.resume()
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

                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]{
                    guard let status = json["status"] as? String else {
                           DispatchQueue.main.async {
                               self.hideLoader()
                           }
                           return
                       }

                    print("⏳ STATUS:", status)
                    print("📦 FULL JSON:", json)

                    // ✅ SUCCESS CASE
                    if status == "succeeded" {

                        var imageURLString: String?

                        // 🔥 HANDLE BOTH CASES
                        if let outputArray = json["output"] as? [String] {
                            imageURLString = outputArray.first
                        } else if let outputString = json["output"] as? String {
                            imageURLString = outputString
                        }

                        guard let imageURL = imageURLString,
                              let finalURL = URL(string: imageURL) else {
                            print("❌ INVALID OUTPUT FORMAT")
                            return
                        }

                        print("🔥 OUTPUT URL:", imageURL)

                        // 🔥 DOWNLOAD FINAL IMAGE
                        URLSession.shared.dataTask(with: finalURL) { data, _, _ in

                            guard let data = data,
                                  let image = UIImage(data: data) else {
                                print("❌ image download fail")
                                return
                            }

                            DispatchQueue.main.async {

                                print("🚀 OPENING TRYON SCREEN")

                                let storyboard = UIStoryboard(name: "Main", bundle: nil)

                                let vc = storyboard.instantiateViewController(
                                    withIdentifier: "TryOnViewController"
                                ) as! TryOnViewController

                                vc.resultImage = image   // FINAL IMAGE PASS
                                vc.userTemplateImage = UserImageManager.shared.loadImage()
                                vc.garmentImage = self.generateCombinedOutfitImage()

                                self.presentFullSheet(vc)
                            }

                        }.resume()
                    }

                    // ⏳ STILL PROCESSING
                    else if status == "processing" {

                        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
                            self.pollResult(url: url)
                        }
                    }

                    // ❌ FAILED CASE
                    else if status == "failed" {

                        DispatchQueue.main.async {
                            self.hideLoader()
                        }

                        print("❌ Try-on failed")
                    }
                }

            }.resume()
        }

        func presentMissingProfilePhotoPrompt() {
            DispatchQueue.main.async {
                let alert = UIAlertController(
                    title: "Add Your Full-Body Photo",
                    message: "Upload a clear full-body photo in Profile first so AI try-on can use your saved image.",
                    preferredStyle: .alert
                )

                alert.addAction(UIAlertAction(title: "Add Photo", style: .default) { _ in
                    let vc = ProfileViewController()
                    self.navigationController?.pushViewController(vc, animated: true)
                })
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

                self.present(alert, animated: true)
            }
        }
        // MARK: - Size

        func collectionView(_ collectionView: UICollectionView,
                            layout collectionViewLayout: UICollectionViewLayout,
                            sizeForItemAt indexPath: IndexPath) -> CGSize {

            let width = collectionView.bounds.width - 32

            switch items[indexPath.item] {
            case .image:
                return CGSize(width: width, height: 560)
            case .button, .secondaryButton:
                return CGSize(width: width, height: 60)
            }
        }
    }
