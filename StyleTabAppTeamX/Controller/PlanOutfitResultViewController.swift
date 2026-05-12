import UIKit

final class PlanOutfitResultViewController: UIViewController {
    
    var selectedColor: String = ""
    var selectedStyle: String = ""
    var selectedFit: String = ""
    
    var selectedGarmentImage: UIImage?
    var loader: UIActivityIndicatorView?
    var loadingLabel: UILabel?
    private var generatedOutfits: [[ClothingItem]] = []

    @IBOutlet weak var collectionView: UICollectionView!

    var occasion: String = ""
    var time: String = ""
    var selectedDate: Date?

    private var currentIndex = 0

    // 🔥 Dummy Outfit (same UI, no change)
    

   
    enum Item {
        case info
        case image
        case button(String)
        case secondaryButton(String)
    }

    private let items: [Item] = [
        .info,
        .image,
        .button("Try on Yourself"),
        .secondaryButton("Save Outfit")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        
        generateOutfits()

        view.backgroundColor = .black
        updateTitle()

        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .black

        collectionView.register(
            PlanInfoCell.self,
            forCellWithReuseIdentifier: PlanInfoCell.identifier
        )

        collectionView.register(UINib(nibName: "OutfitImageCell", bundle: nil),
                                forCellWithReuseIdentifier: "OutfitImageCell")

        collectionView.register(UINib(nibName: "PrimaryButtonCell", bundle: nil),
                                forCellWithReuseIdentifier: "PrimaryButtonCell")

        setupLayout()

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeScreen)
        )
    }

    private func setupLayout() {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)
        collectionView.collectionViewLayout = layout
    }

    private func updateTitle() {
        title = "\(currentIndex + 1) of \(generatedOutfits.count)"
    }

    @objc private func closeScreen() {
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

    // 🔥 CONVERT TO CLOTHING ITEM (CRITICAL FIX)

    @IBAction func saveOutfitTapped(_ sender: UIButton) {
        saveCurrentOutfitToUpcomingEvents()
    }

    private func saveCurrentOutfitToUpcomingEvents() {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"

        let dateString = formatter.string(from: selectedDate ?? Date())
        let combinedImage = generateCombinedOutfitImage()
        print("COMBINED IMAGE EXISTS:", combinedImage != nil)
        let event = EventModel(
            title: occasion,
            time: time,
            date: dateString,
            status: .ready,
            image: combinedImage
        )

        EventManager.shared.events.append(event)
        closeToStyleTab()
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
}

// MARK: - CollectionView

extension PlanOutfitResultViewController: UICollectionViewDataSource,
UICollectionViewDelegate,
UICollectionViewDelegateFlowLayout {
    
    func generateOutfits() {

        let wardrobe = WardrobeStore.shared.getAllItems()

        let combos = OutfitGenerator.generate(from: wardrobe)

        generatedOutfits = combos.map { combo in

            var items: [ClothingItem] = []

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

        currentIndex = 0
        updateTitle()
        collectionView.reloadData()
    }
    
    func generateCombinedOutfitImage() -> UIImage? {
        guard generatedOutfits.indices.contains(currentIndex),
              let outfitImage = OutfitImageBuilder.build(from: generatedOutfits[currentIndex]) else {
            return nil
        }

        let canvasSize = CGSize(width: 512, height: 512)
        let inset: CGFloat = 32
        let maxImageSize = CGSize(
            width: canvasSize.width - inset * 2,
            height: canvasSize.height - inset * 2
        )

        let imageAspect = outfitImage.size.width / outfitImage.size.height
        let targetAspect = maxImageSize.width / maxImageSize.height
        let drawSize: CGSize

        if imageAspect > targetAspect {
            drawSize = CGSize(
                width: maxImageSize.width,
                height: maxImageSize.width / imageAspect
            )
        } else {
            drawSize = CGSize(
                width: maxImageSize.height * imageAspect,
                height: maxImageSize.height
            )
        }

        let drawRect = CGRect(
            x: (canvasSize.width - drawSize.width) / 2,
            y: (canvasSize.height - drawSize.height) / 2,
            width: drawSize.width,
            height: drawSize.height
        )

        return UIGraphicsImageRenderer(size: canvasSize).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: canvasSize))
            outfitImage.draw(in: drawRect)
        }
    }
    
    

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        switch items[indexPath.item] {

        case .info:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: PlanInfoCell.identifier,
                for: indexPath
            ) as! PlanInfoCell

            cell.configure(
                occasion: occasion,
                time: time
            )

            return cell

        case .image:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "OutfitImageCell",
                for: indexPath
            ) as! OutfitImageCell

            let clothingItems = generatedOutfits.isEmpty
                ? []
                : generatedOutfits[currentIndex]
            cell.configure(
                clothingItems: clothingItems,
                currentIndex: currentIndex,
                total: generatedOutfits.count
            )

            cell.onNext = { [weak self] in
                guard let self = self else { return }
                if self.currentIndex < self.generatedOutfits.count - 1 {
                    self.currentIndex += 1
                    self.updateTitle()
                    self.collectionView.reloadItems(at: [IndexPath(item: 1, section: 0)])
                }
            }

            cell.onPrev = { [weak self] in
                guard let self = self else { return }
                if self.currentIndex > 0 {
                    self.currentIndex -= 1
                    self.updateTitle()
                    self.collectionView.reloadItems(at: [IndexPath(item: 1, section: 0)])
                }
            }

            return cell

        case .button(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            cell.configure(title: title, style: .primary)

            cell.onTap = { [weak self] in
                self?.startTryOnFlow()
            }
            
            return cell

        case .secondaryButton(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            cell.configure(title: title, style: .secondary)
            cell.onTap = { [weak self] in
                self?.saveCurrentOutfitToUpcomingEvents()
            }
            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = collectionView.bounds.width - 32

        switch items[indexPath.item] {
        case .info:
            return CGSize(width: width, height: 90)
        case .image:
            return CGSize(width: width, height: 560)
        case .button, .secondaryButton:
            return CGSize(width: width, height: 60)
        }
    }
    
    func loadImage(from fileName: String) -> UIImage? {
        let docURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fullURL = docURL.appendingPathComponent(fileName)
        return UIImage(contentsOfFile: fullURL.path)
    }
    
    func startTryOnFlow() {

        print("🔥 PLAN TRY ON START")

        guard let userImage = UserImageManager.shared.loadImage() else {
            print("❌ user image missing")
            return
        }

        // ✅ current outfit image
       
        let outfit = generatedOutfits[currentIndex]

        // sirf upper body pick karo
        guard let shirtItem = outfit.first(where: { $0.category == .upper }) else {
            print("❌ shirt not found")
            return
        }

        guard let garmentImage = loadImage(from: shirtItem.imageName) else {
            print("❌ shirt load fail")
            return
        }

        self.selectedGarmentImage = garmentImage

        showLoader()
        updateLoadingText("Uploading images...")

        // upload user
        ImageUploadManager.shared.uploadImage(userImage) { personURL in

            guard let personURL = personURL else {
                print("❌ person upload fail")
                return
            }

            // upload outfit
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
                    self.updateLoadingText("Processing AI result...")   // 🔥 ADD THIS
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
                print("📦 FULL JSON:", json)   // 🔥 DEBUG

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

                            vc.resultImage = image   // 🔥 FINAL IMAGE PASS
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
}
