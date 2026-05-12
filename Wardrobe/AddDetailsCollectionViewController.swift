import UIKit
import Vision
import PhotosUI
import CoreImage
 
class AddDetailsCollectionViewController: UICollectionViewController,
                                          UINavigationControllerDelegate {
 
    var selectedImage: UIImage?
    var selectedItemName: String = ""
    var selectedBrand: String = ""
    var selectedColor: String = ""
    var selectedSubcategory: String = ""
 
    // MARK: - AI State
    private var isAnalysing = false
    private var aiLoadingView: UIView?
    private var hasProcessedCurrentImage = false
 
    let subCategoryMap: [String: [String]] = [
        "Upper":      ["T-Shirts","Shirts","Blouses","Sweaters","Hoodies"],
        "Bottoms":    ["Jeans","Pants","Shorts","Skirts"],
        "Dresses":    ["Casual","Evening","Party"],
        "Outerwear":  ["Jackets","Coats"],
        "Accessories":["Bags","Watches","Jewelry"],
        "Shoes":      ["Sneakers","Boots","Heels"]
    ]
 
    var sections: [TageSectionModel] = [
        TageSectionModel(title: "Category",
                         defaultItems: ["Upper","Bottoms","Dresses","Outerwear","Accessories","Shoes"],
                         aiItems: [], userItems: []),
        TageSectionModel(title: "Season",
                         defaultItems: ["Winter","Summer","All Season"],
                         aiItems: [], userItems: []),
        TageSectionModel(title: "Occasion",
                         defaultItems: ["Casual","Formal","Party","Work","Sport","Beach","Evening"],
                         aiItems: [], userItems: []),
        TageSectionModel(title: "Fabric",
                         defaultItems: ["Cotton","Denim","Silk","Wool","Leather","Linen","Velvet"],
                         aiItems: [], userItems: []),
        TageSectionModel(title: "Status",
                         defaultItems: ["Available","In Laundry","Needs Repair","Lent Out","Borrowed"],
                         aiItems: [], userItems: []),
        TageSectionModel(title: "Condition",
                         defaultItems: ["New","Fresh","Used","Worn Out"],
                         aiItems: [], userItems: [])
    ]
 
    let sectionsWithAddButton: Set<String> = ["Occasion","Fabric","Status","Condition"]

 
    var subcategoryItems: [String] = []
    var userSubcategoryItems: [String] = []
    var isSubcategoryVisible = false
 
    private var pendingColorHex: String = ""
    private var pendingUIColor: UIColor = .clear
 
    // MARK: - Section Helpers
    func isColorSection(_ section: Int) -> Bool {
        let base = 1 + sections.count + (isSubcategoryVisible ? 1 : 0)
        return section == base
    }
    func isBrandSection(_ section: Int) -> Bool {
        let base = 1 + sections.count + (isSubcategoryVisible ? 1 : 0)
        return section == base + 1
    }
 
    // MARK: - viewDidLoad
    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .dark
        title = "Add Details"
        navigationItem.largeTitleDisplayMode = .never
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Save", style: .done, target: self, action: #selector(saveTapped))
        applyTheme()
        collectionView.alwaysBounceVertical = true
        registerCells()
        collectionView.setCollectionViewLayout(createLayout(), animated: false)
        if selectedImage == nil {
            showImageSourcePicker()
        } else {
            processCurrentImageIfNeeded()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyTheme()
    }

    private func applyTheme() {
        view.backgroundColor = WardrobeTheme.background(traitCollection)
        collectionView?.backgroundColor = WardrobeTheme.background(traitCollection)
        navigationController?.navigationBar.tintColor = WardrobeTheme.accent(traitCollection)
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: WardrobeTheme.title(traitCollection)]
        navigationController?.navigationBar.barTintColor = WardrobeTheme.background(traitCollection)
    }
 
    // MARK: - Image Source Picker
    func showImageSourcePicker() {
        let alert = UIAlertController(title: "Add Photo",
                                      message: "Choose a source",
                                      preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "📷 Camera", style: .default) { [weak self] _ in
            self?.openCamera()
        })
        alert.addAction(UIAlertAction(title: "🖼 Photo Library", style: .default) { [weak self] _ in
            self?.openGallery()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
 
    private func openCamera() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let cameraVC = storyboard.instantiateViewController(
            withIdentifier: "CameraViewController") as? CameraViewController else { return }
        cameraVC.cameraMode = .addClothing
        cameraVC.onImageCaptured = { [weak self] image in
            DispatchQueue.main.async {
                self?.handlePickedImage(image)
            }
        }
        navigationController?.pushViewController(cameraVC, animated: true)
    }
 
    // ✅ FIXED: Using PHPickerViewController instead of UIImagePickerController
    // UIImagePickerController is broken on iOS 26 beta simulator
    private func openGallery() {
        print("📂 openGallery called")
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }

    private func handlePickedImage(_ image: UIImage) {
        selectedImage = image
        hasProcessedCurrentImage = false
        collectionView.reloadSections(IndexSet(integer: 0))
        processCurrentImageIfNeeded()
    }

    private func processCurrentImageIfNeeded() {
        guard let image = selectedImage, !hasProcessedCurrentImage else { return }
        hasProcessedCurrentImage = true
        runAIAnalysis(on: image)

        removeBackground(from: image) { [weak self] result in
            guard let self, let cleaned = result else { return }
            DispatchQueue.main.async {
                self.selectedImage = cleaned
                self.collectionView.reloadSections(IndexSet(integer: 0))
            }
        }
    }
 
    // MARK: - ✨ AI Auto Fill
 
    private func runAIAnalysis(on image: UIImage) {
        print("🚀 AI analysis started")
        guard !isAnalysing else { return }
        isAnalysing = true
        showAILoadingOverlay()
 
        ClothingAIAnalyser.shared.analyse(image: image) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.hideAILoadingOverlay()
                self.isAnalysing = false
 
                switch result {
                case .success(let analysis):
                    self.applyAIResults(analysis)
                case .failure(let error):
                    self.showAlert(title: "AI Error", message: error.localizedDescription)
                }
            }
        }
    }
 
    private func applyAIResults(_ analysis: ClothingAnalysis) {
 
        // ── Category ──
        if let catIdx = sections.firstIndex(where: { $0.title == "Category" }),
           !analysis.category.isEmpty {
            sections[catIdx].selectedItems = [analysis.category]
            let subs = subCategoryMap[analysis.category] ?? []
            subcategoryItems     = subs
            userSubcategoryItems = []
            selectedSubcategory  = ""
            isSubcategoryVisible = !subs.isEmpty
 
            if !analysis.subcategory.isEmpty {
                if subs.contains(analysis.subcategory) {
                    selectedSubcategory = analysis.subcategory
                } else {
                    userSubcategoryItems.append(analysis.subcategory)
                    selectedSubcategory = analysis.subcategory
                }
            }
        }
 
        // ── Season ──
        if let idx = sections.firstIndex(where: { $0.title == "Season" }),
           !analysis.season.isEmpty {
            sections[idx].selectedItems = [normalizedSeasonSelection(analysis.season)]
        }
 
        // ── Occasion ──
        if let idx = sections.firstIndex(where: { $0.title == "Occasion" }) {
            if !analysis.occasion.isEmpty {
                if !sections[idx].defaultItems.contains(analysis.occasion) {
                    sections[idx].userItems.append(analysis.occasion)
                }
                sections[idx].selectedItems = [analysis.occasion]
            }
        }
 
        // ── Fabric ──
        if let idx = sections.firstIndex(where: { $0.title == "Fabric" }) {
            if !analysis.fabric.isEmpty {
                if !sections[idx].defaultItems.contains(analysis.fabric) {
                    sections[idx].userItems.append(analysis.fabric)
                }
                sections[idx].selectedItems = [analysis.fabric]
            }
        }
 
        // ── Colour ──
        // ── Colour ──
        if !analysis.colour.isEmpty {
            let normalized = normalizedColorValue(from: analysis.colour)
            selectedColor = normalized
            // Map AI colour name to a basic colour the UI understands
            let colourMapping: [String: String] = [
                "navy blue": "blue", "navy": "blue",
                "olive green": "green", "olive": "green",
                "light blue": "blue", "sky blue": "blue",
                "dark green": "green", "forest green": "green",
                "light pink": "pink", "hot pink": "pink",
                "dark gray": "gray", "light gray": "gray",
                "off white": "white", "cream": "white",
                "burgundy": "red", "maroon": "red",
                "beige": "brown", "tan": "brown",
                "coral": "orange", "salmon": "orange"
            ]
            if let mapped = colourMapping[normalized.lowercased()] {
                selectedColor = mapped
            }
        }
 
        // ── Brand ──
        if !analysis.brand.isEmpty { selectedBrand = analysis.brand }
 
        collectionView.reloadData()
        showAISuccessToast()
    }

    private func normalizedColorValue(from value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        return trimmed.hasPrefix("#") ? trimmed.uppercased() : trimmed.lowercased()
    }
 
    // MARK: - AI Loading Overlay
 
    private func showAILoadingOverlay() {
        let overlay = UIView()
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.backgroundColor = UIColor.black.withAlphaComponent(0.75)
        overlay.layer.cornerRadius = 20
 
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis      = .vertical
        stack.alignment = .center
        stack.spacing   = 14
 
        let spinner = UIActivityIndicatorView(style: .large)
        spinner.color = UIColor(red: 0.66, green: 0.33, blue: 0.97, alpha: 1)
        spinner.startAnimating()
 
        let label = UILabel()
        label.text          = "✨ AI is analysing your outfit..."
        label.textColor     = .white
        label.font          = .systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
 
        let subLabel = UILabel()
        subLabel.text          = "Detecting category, colour & more"
        subLabel.textColor     = UIColor.white.withAlphaComponent(0.6)
        subLabel.font          = .systemFont(ofSize: 12)
        subLabel.textAlignment = .center
 
        stack.addArrangedSubview(spinner)
        stack.addArrangedSubview(label)
        stack.addArrangedSubview(subLabel)
        overlay.addSubview(stack)
        view.addSubview(overlay)
 
        NSLayoutConstraint.activate([
            overlay.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            overlay.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            overlay.widthAnchor.constraint(equalToConstant: 280),
            overlay.heightAnchor.constraint(equalToConstant: 140),
            stack.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: overlay.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: overlay.trailingAnchor, constant: -16)
        ])
 
        aiLoadingView = overlay
    }
 
    private func hideAILoadingOverlay() {
        UIView.animate(withDuration: 0.2) {
            self.aiLoadingView?.alpha = 0
        } completion: { _ in
            self.aiLoadingView?.removeFromSuperview()
            self.aiLoadingView = nil
        }
    }
 
    private func showAISuccessToast() {
        let toast = UILabel()
        toast.text            = "✅ Details auto-filled by AI"
        toast.textColor       = .white
        toast.backgroundColor = UIColor(red: 0.20, green: 0.78, blue: 0.35, alpha: 0.95)
        toast.font            = .systemFont(ofSize: 14, weight: .semibold)
        toast.textAlignment   = .center
        toast.layer.cornerRadius = 14
        toast.clipsToBounds   = true
        toast.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toast)
 
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            toast.widthAnchor.constraint(equalToConstant: 240),
            toast.heightAnchor.constraint(equalToConstant: 44)
        ])
 
        UIView.animate(withDuration: 0.3, delay: 2.5, options: .curveEaseOut) {
            toast.alpha = 0
        } completion: { _ in
            toast.removeFromSuperview()
        }
    }
 
    // MARK: - Background Removal
    private func removeBackground(from image: UIImage,
                                  completion: @escaping (UIImage?) -> Void) {
        let normalized = resizedImageIfNeeded(normalizedImage(from: image), maxDimension: 1400)
        guard let cgImage = normalized.cgImage else {
            completion(image)
            return
        }

        if #available(iOS 17.0, *) {
            let request = VNGenerateForegroundInstanceMaskRequest()
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                    guard let result = request.results?.first,
                          !result.allInstances.isEmpty else {
                        completion(self.removeLightBackgroundFallback(from: normalized) ?? image)
                        return
                    }
                    let maskBuffer = try result.generateScaledMaskForImage(
                        forInstances: result.allInstances, from: handler)
                    let cutout = self.applyMask(maskBuffer: maskBuffer, to: normalized) ?? normalized
                    completion(self.removeLightBackgroundFallback(from: cutout) ?? cutout)
                } catch {
                    print("⚠️ Background removal failed:", error.localizedDescription)
                    completion(self.removeLightBackgroundFallback(from: normalized) ?? image)
                }
            }
        } else {
            completion(removeLightBackgroundFallback(from: normalized) ?? image)
        }
    }
 
    @available(iOS 17.0, *)
    private func applyMask(maskBuffer: CVPixelBuffer, to image: UIImage) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        let maskCI     = CIImage(cvPixelBuffer: maskBuffer)
        let originalCI = CIImage(cgImage: cgImage)
        guard let filter = CIFilter(name: "CIBlendWithMask") else { return nil }
        filter.setValue(originalCI, forKey: kCIInputImageKey)
        filter.setValue(CIImage(color: .clear).cropped(to: originalCI.extent),
                        forKey: kCIInputBackgroundImageKey)
        filter.setValue(maskCI, forKey: kCIInputMaskImageKey)
        guard let output = filter.outputImage else { return nil }
        let ctx = CIContext()
        guard let result = ctx.createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: result, scale: image.scale, orientation: .up)
    }

    private func normalizedImage(from image: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = image.scale
        format.opaque = false

        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    private func resizedImageIfNeeded(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let maxSide = max(image.size.width, image.size.height)
        guard maxSide > maxDimension, maxSide > 0 else { return image }

        let scaleRatio = maxDimension / maxSide
        let targetSize = CGSize(width: image.size.width * scaleRatio,
                                height: image.size.height * scaleRatio)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false

        return UIGraphicsImageRenderer(size: targetSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }

    private func removeLightBackgroundFallback(from image: UIImage) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }

        let width = cgImage.width
        let height = cgImage.height
        guard width > 1, height > 1 else { return image }

        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var pixels = [UInt8](repeating: 0, count: width * height * bytesPerPixel)

        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        let background = averageBorderColor(in: pixels, width: width, height: height)
        let backgroundBrightness = (background.r + background.g + background.b) / 3
        guard backgroundBrightness > 150 else { return image }

        var visited = [UInt8](repeating: 0, count: width * height)
        var queue: [Int] = []
        queue.reserveCapacity(min(width * 2 + height * 2, width * height))

        func shouldTreatAsBackground(_ position: Int) -> Bool {
            let offset = position * bytesPerPixel
            let r = Int(pixels[offset])
            let g = Int(pixels[offset + 1])
            let b = Int(pixels[offset + 2])
            let alpha = Int(pixels[offset + 3])
            let brightness = (r + g + b) / 3
            let saturation = max(r, max(g, b)) - min(r, min(g, b))
            let distance = abs(r - background.r) + abs(g - background.g) + abs(b - background.b)

            guard alpha > 0 else { return true }
            if distance < 60 && brightness > 150 { return true }
            if distance < 95 && brightness > 145 && saturation < 75 { return true }
            if brightness > 242 && saturation < 28 { return true }
            return false
        }

        func enqueueIfNeeded(x: Int, y: Int) {
            let position = y * width + x
            guard visited[position] == 0, shouldTreatAsBackground(position) else { return }
            visited[position] = 1
            queue.append(position)
        }

        for x in 0..<width {
            enqueueIfNeeded(x: x, y: 0)
            enqueueIfNeeded(x: x, y: height - 1)
        }

        if height > 2 {
            for y in 1..<(height - 1) {
                enqueueIfNeeded(x: 0, y: y)
                enqueueIfNeeded(x: width - 1, y: y)
            }
        }

        var head = 0
        while head < queue.count {
            let position = queue[head]
            head += 1

            let x = position % width
            let y = position / width

            if x > 0 { enqueueIfNeeded(x: x - 1, y: y) }
            if x + 1 < width { enqueueIfNeeded(x: x + 1, y: y) }
            if y > 0 { enqueueIfNeeded(x: x, y: y - 1) }
            if y + 1 < height { enqueueIfNeeded(x: x, y: y + 1) }
        }

        for position in queue {
            let offset = position * bytesPerPixel
            pixels[offset + 3] = 0
        }

        for position in 0..<(width * height) where visited[position] == 0 {
            let x = position % width
            let y = position / width
            let offset = position * bytesPerPixel
            var touchesBackground = false

            if x > 0 && visited[position - 1] == 1 { touchesBackground = true }
            if x + 1 < width && visited[position + 1] == 1 { touchesBackground = true }
            if y > 0 && visited[position - width] == 1 { touchesBackground = true }
            if y + 1 < height && visited[position + width] == 1 { touchesBackground = true }

            if touchesBackground {
                pixels[offset + 3] = UInt8(Double(pixels[offset + 3]) * 0.88)
            }
        }

        guard let output = context.makeImage() else { return nil }
        return UIImage(cgImage: output, scale: image.scale, orientation: .up)
    }

    private func averageBorderColor(in pixels: [UInt8], width: Int, height: Int) -> (r: Int, g: Int, b: Int) {
        let step = max(1, min(width, height) / 60)
        var totalR = 0
        var totalG = 0
        var totalB = 0
        var count = 0

        func addPixel(x: Int, y: Int) {
            let index = (y * width + x) * 4
            totalR += Int(pixels[index])
            totalG += Int(pixels[index + 1])
            totalB += Int(pixels[index + 2])
            count += 1
        }

        for x in stride(from: 0, to: width, by: step) {
            addPixel(x: x, y: 0)
            addPixel(x: x, y: height - 1)
        }

        if height > 2 {
            for y in stride(from: step, to: height - 1, by: step) {
                addPixel(x: 0, y: y)
                addPixel(x: width - 1, y: y)
            }
        }

        guard count > 0 else { return (255, 255, 255) }
        return (totalR / count, totalG / count, totalB / count)
    }
 
    // MARK: - Save
    @objc func saveTapped() {
        guard let image = selectedImage else {
            showAlert(title: "Missing Image", message: "Please add a photo."); return }
        guard let categoryRaw = sections.first(where: { $0.title == "Category" })?.selectedItems.first else {
            showAlert(title: "Missing Category", message: "Please select a category."); return }
 
        let categoryType: CategoryType
        switch categoryRaw.lowercased() {
        case "upper":       categoryType = .upper
        case "bottoms":     categoryType = .bottoms
        case "dresses":     categoryType = .dresses
        case "outerwear":   categoryType = .outerwear
        case "shoes":       categoryType = .shoes
        case "accessories": categoryType = .accessories
        default:            categoryType = .upper
        }
 
        let season: Season
        switch sections.first(where: { $0.title == "Season" })?.selectedItems.first?.lowercased() ?? "" {
        case "winter":        season = .winter
        case "all season":    season = .allSeason
        default:              season = .summer
        }
 
        let occasion = sections.first { $0.title == "Occasion" }?.selectedItems.first ?? ""
        let fabric   = sections.first { $0.title == "Fabric"   }?.selectedItems.first ?? ""
        let size     = sections.first { $0.title == "Size"     }?.selectedItems.first ?? ""
        let status   = sections.first { $0.title == "Status"   }?.selectedItems.first ?? "Available"
        let subCat   = selectedSubcategory.isEmpty ? categoryRaw : selectedSubcategory
 
        guard let imageName = ImageStorage.saveImage(image) else {
            showAlert(title: "Error", message: "Could not save image."); return }
 
        let newItem = ClothingItem(
            id: UUID(),
            name: resolvedItemName(categoryRaw: categoryRaw),
            category: categoryType, subCategory: subCat,
            imageName: imageName, brand: selectedBrand, color: selectedColor,
            season: season, occasion: occasion, price: 0.0, timesWorn: 0,
            addedAt: Date(), fit: "Regular", fabric: fabric, size: size,
            isFavourite: false,
            itemIsDeleted: (status == "Lent Out" || status == "Borrowed"),
            status: status
        )
        WardrobeStore.shared.addItem(newItem)
        NotificationCenter.default.post(name: NSNotification.Name("ItemAdded"), object: nil)
        navigationController?.popViewController(animated: true)
    }

    private func resolvedItemName(categoryRaw: String) -> String {
        let typedName = selectedItemName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !typedName.isEmpty { return typedName }

        let brand = selectedBrand.trimmingCharacters(in: .whitespacesAndNewlines)
        return brand.isEmpty ? categoryRaw : "\(brand) \(categoryRaw)"
    }
 
    private func showAlert(title: String, message: String) {
        let a = UIAlertController(title: title, message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }
 
    // MARK: - Register Cells
    private func registerCells() {
        collectionView.register(UINib(nibName: "AddDetailsImageCell", bundle: nil),
                                forCellWithReuseIdentifier: "AddDetailsImageCell")
        collectionView.register(UINib(nibName: "CategoryChipCell", bundle: nil),
                                forCellWithReuseIdentifier: "CategoryChipCell")
        collectionView.register(UINib(nibName: "ColorSectionCell", bundle: nil),
                                forCellWithReuseIdentifier: "ColorSectionCell")
        collectionView.register(UINib(nibName: "BrandSectionCell", bundle: nil),
                                forCellWithReuseIdentifier: "BrandSectionCell")
        collectionView.register(UICollectionReusableView.self,
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                withReuseIdentifier: "Header")
    }
 
    // MARK: - Data Source
 
    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1 + sections.count + (isSubcategoryVisible ? 1 : 0) + 2
    }
 
    override func collectionView(_ collectionView: UICollectionView,
                                 numberOfItemsInSection section: Int) -> Int {
        if section == 0 { return 1 }
        if isColorSection(section) { return 1 }
        if isBrandSection(section) { return 1 }
 
        if isSubcategoryVisible && section == 2 {
            return subcategoryItems.count + userSubcategoryItems.count + 1
        }
 
        let adjustedIndex = section - 1
        let actualIndex = isSubcategoryVisible && adjustedIndex > 1 ? adjustedIndex - 1 : adjustedIndex
        let sectionData = sections[actualIndex]
        let addButton = sectionsWithAddButton.contains(sectionData.title) ? 1 : 0
        return sectionData.allItems.count + addButton
    }
 
    override func collectionView(_ collectionView: UICollectionView,
                                 cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "AddDetailsImageCell", for: indexPath) as! AddDetailsImageCell
            cell.configure(image: selectedImage, itemName: selectedItemName)
            cell.onNameChanged = { [weak self] text in
                self?.selectedItemName = text
            }
            return cell
        }
 
        if isColorSection(indexPath.section) {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "ColorSectionCell", for: indexPath) as! ColorSectionCell
            cell.configure(colors: ["black","white","blue","green","pink","purple",
                                    "brown","gray","yellow","red","orange"],
                           selectedColor: selectedColor)
            cell.onColorSelected  = { [weak self] c in self?.selectedColor = c.first ?? "" }
            cell.onAddColorTapped = { [weak self] in self?.showColorPickerSheet() }
            return cell
        }
 
        if isBrandSection(indexPath.section) {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "BrandSectionCell", for: indexPath) as! BrandSectionCell
            cell.configure(title: "Brand",
                           placeholder: "e.g., Zara, H&M, Nike...",
                           text: selectedBrand)
            cell.onTextChanged = { [weak self] t in self?.selectedBrand = t }
            return cell
        }
 
        if isSubcategoryVisible && indexPath.section == 2 {
            let allSubItems = subcategoryItems + userSubcategoryItems
            let isAddButton = indexPath.item == allSubItems.count
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "CategoryChipCell", for: indexPath) as! CategoryChipCell
            cell.showsGlassEffect = true
            if isAddButton { cell.configureAddButton() }
            else {
                let item = allSubItems[indexPath.item]
                cell.configure(text: item, selected: selectedSubcategory == item)
            }
            return cell
        }
 
        let adjustedIndex = indexPath.section - 1
        let actualIndex = isSubcategoryVisible && adjustedIndex > 1 ? adjustedIndex - 1 : adjustedIndex
        let sectionData = sections[actualIndex]
        let hasAdd = sectionsWithAddButton.contains(sectionData.title)
        let isAdd  = hasAdd && indexPath.item == sectionData.allItems.count
 
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "CategoryChipCell", for: indexPath) as! CategoryChipCell
        cell.showsGlassEffect = true
        if isAdd { cell.configureAddButton() }
        else {
            let item = sectionData.allItems[indexPath.item]
            cell.configure(text: item, selected: sectionData.selectedItems.contains(item))
        }
        return cell
    }
 
    // MARK: - Headers
    override func collectionView(_ collectionView: UICollectionView,
                                 viewForSupplementaryElementOfKind kind: String,
                                 at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind, withReuseIdentifier: "Header", for: indexPath)
        header.subviews.forEach { $0.removeFromSuperview() }
 
        if isColorSection(indexPath.section) { return header }
 
        let label = UILabel(frame: CGRect(x: 8, y: 16,
                                          width: header.bounds.width - 24, height: 24))
        label.textColor = UIColor.white.withAlphaComponent(0.92)
        label.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        label.autoresizingMask = [.flexibleWidth]
 
        if isBrandSection(indexPath.section) { label.text = "BRAND" }
        else if isSubcategoryVisible && indexPath.section == 2 { label.text = "SUBCATEGORY" }
        else {
            let rawIdx    = indexPath.section - 1
            let actualIdx = (isSubcategoryVisible && rawIdx > 1) ? rawIdx - 1 : rawIdx
            if actualIdx >= 0 && actualIdx < sections.count {
                label.text = sections[actualIdx].title.uppercased()
            }
        }
        header.addSubview(label)
        return header
    }
 
    // MARK: - Did Select
    override func collectionView(_ collectionView: UICollectionView,
                                 didSelectItemAt indexPath: IndexPath) {
        if indexPath.section == 0 { return }
        if isColorSection(indexPath.section) { return }
        if isBrandSection(indexPath.section) { return }
 
        if isSubcategoryVisible && indexPath.section == 2 {
            let allSubItems = subcategoryItems + userSubcategoryItems
            if indexPath.item == allSubItems.count { showAddSubcategoryAlert(); return }
            let item = allSubItems[indexPath.item]
            selectedSubcategory = (selectedSubcategory == item) ? "" : item
            collectionView.reloadSections(IndexSet(integer: 2)); return
        }
 
        let adjustedIndex = indexPath.section - 1
        let actualIndex = isSubcategoryVisible && adjustedIndex > 1 ? adjustedIndex - 1 : adjustedIndex
        var sectionData = sections[actualIndex]
        let hasAdd = sectionsWithAddButton.contains(sectionData.title)
        let isAdd  = hasAdd && indexPath.item == sectionData.allItems.count
        if isAdd { showAddChipAlert(for: actualIndex); return }
 
        let item = sectionData.allItems[indexPath.item]
 
        if actualIndex == 0 {
            sectionData.selectedItems.removeAll()
            sectionData.selectedItems.append(item)
            sections[actualIndex] = sectionData
            let newSubItems = subCategoryMap[item] ?? []
            let wasVisible  = isSubcategoryVisible
            subcategoryItems     = newSubItems
            userSubcategoryItems = []
            selectedSubcategory  = ""
            isSubcategoryVisible = !newSubItems.isEmpty
            collectionView.performBatchUpdates({
                if wasVisible { self.collectionView.deleteSections(IndexSet(integer: 2)) }
                if self.isSubcategoryVisible { self.collectionView.insertSections(IndexSet(integer: 2)) }
                self.collectionView.reloadSections(IndexSet(integer: 1))
            }, completion: nil)
        } else {
            if allowsSingleSelection(in: sectionData.title) {
                sectionData.selectedItems = sectionData.selectedItems.contains(item) ? [] : [item]
            } else if sectionData.selectedItems.contains(item) {
                sectionData.selectedItems.removeAll { $0 == item }
            } else {
                sectionData.selectedItems.append(item)
            }
            sections[actualIndex] = sectionData
            collectionView.reloadSections(IndexSet(integer: indexPath.section))
        }
    }
 
    // MARK: - Alerts
    private func showAddChipAlert(for sectionIndex: Int) {
        let title = sections[sectionIndex].title
        let alert = UIAlertController(title: "Add \(title)",
                                      message: "Enter a custom tag",
                                      preferredStyle: .alert)
        alert.addTextField {
            $0.placeholder = "e.g., My custom tag"
            $0.autocapitalizationType = .words
        }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self,
                  let text = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !text.isEmpty,
                  !self.sections[sectionIndex].allItems.contains(text) else { return }
            self.sections[sectionIndex].userItems.append(text)
            if self.allowsSingleSelection(in: self.sections[sectionIndex].title) {
                self.sections[sectionIndex].selectedItems = [text]
            } else {
                self.sections[sectionIndex].selectedItems.append(text)
            }
            let targetSection = sectionIndex + 1 + (self.isSubcategoryVisible ? 1 : 0)
            self.collectionView.reloadSections(IndexSet(integer: targetSection))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
 
    private func showAddSubcategoryAlert() {
        let alert = UIAlertController(title: "Add Subcategory",
                                      message: "Enter a custom subcategory",
                                      preferredStyle: .alert)
        alert.addTextField {
            $0.placeholder = "e.g., Cargo Pants"
            $0.autocapitalizationType = .words
        }
        alert.addAction(UIAlertAction(title: "Add", style: .default) { [weak self] _ in
            guard let self,
                  let text = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespaces),
                  !text.isEmpty,
                  !(self.subcategoryItems + self.userSubcategoryItems).contains(text) else { return }
            self.userSubcategoryItems.append(text)
            self.selectedSubcategory = text
            self.collectionView.reloadSections(IndexSet(integer: 2))
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
 
    private func showColorPickerSheet() {
        let picker = UIColorPickerViewController()
        picker.title = "Pick a Colour"
        picker.supportsAlpha = false
        picker.delegate = self
        picker.modalPresentationStyle = .pageSheet
        if let sheet = picker.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.prefersScrollingExpandsWhenScrolledToEdge = false
        }
        present(picker, animated: true)
    }

    private func allowsSingleSelection(in sectionTitle: String) -> Bool {
        ["Category", "Season", "Status", "Condition", "Occasion"].contains(sectionTitle)
    }

    private func normalizedSeasonSelection(_ season: String) -> String {
        switch season.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "winter":
            return "Winter"
        case "summer":
            return "Summer"
        default:
            return "All Season"
        }
    }
 
    // MARK: - Layout
    func createLayout() -> UICollectionViewCompositionalLayout {
        let layout = UICollectionViewCompositionalLayout { idx, _ in
            if idx == 0 { return self.imageSectionLayout() }
            if self.isColorSection(idx) { return self.colorSectionLayout() }
            if self.isBrandSection(idx) { return self.brandSectionLayout() }
            return self.chipSectionLayout()
        }
        layout.register(SectionBackgroundView.self,
                        forDecorationViewOfKind: "section-background")
        return layout
    }
 
    func chipSectionLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .estimated(74), heightDimension: .absolute(38)))
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .estimated(38)),
            subitems: [item])
        group.interItemSpacing = .fixed(10)
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 14
        let bg = NSCollectionLayoutDecorationItem.background(elementKind: "section-background")
        bg.contentInsets = NSDirectionalEdgeInsets(top: 2, leading: 12, bottom: 2, trailing: 12)
        section.decorationItems = [bg]
        section.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 26, bottom: 24, trailing: 26)
        let header = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .absolute(42)),
            elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)
        section.boundarySupplementaryItems = [header]
        return section
    }
 
    func imageSectionLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1)))
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .absolute(384)),
            subitems: [item])
        group.contentInsets = .zero
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 0, bottom: 8, trailing: 0)
        return section
    }
 
    func colorSectionLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .estimated(200)))
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .estimated(200)),
            subitems: [item])
        group.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0)
        return section
    }
 
    func brandSectionLayout() -> NSCollectionLayoutSection {
        let item = NSCollectionLayoutItem(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .fractionalHeight(1)))
        let group = NSCollectionLayoutGroup.vertical(
            layoutSize: NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1), heightDimension: .absolute(100)),
            subitems: [item])
        group.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
        let section = NSCollectionLayoutSection(group: group)
        section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0)
        return section
    }
}
 
// MARK: - PHPickerViewControllerDelegate (replaces UIImagePickerController)
extension AddDetailsCollectionViewController: PHPickerViewControllerDelegate {
 
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let result = results.first else { return }
 
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, error in
            guard let self, let image = object as? UIImage else {
                print("❌ Failed to load image:", error?.localizedDescription ?? "unknown")
                return
            }
 
            DispatchQueue.main.async {
                print("🖼 Image loaded from PHPicker")
                self.handlePickedImage(image)
            }
        }
    }
}
 
// MARK: - UIColorPickerViewControllerDelegate
extension AddDetailsCollectionViewController: UIColorPickerViewControllerDelegate {
 
    func colorPickerViewControllerDidFinish(_ viewController: UIColorPickerViewController) {
        let color = viewController.selectedColor
        let hex   = colorToHex(color)
        selectedColor = hex
        collectionView.visibleCells
            .compactMap { $0 as? ColorSectionCell }
            .first?
            .confirmCustomColor(hex: hex, uiColor: color)
    }
 
    func colorPickerViewController(_ viewController: UIColorPickerViewController,
                                   didSelect color: UIColor, continuously: Bool) {}
 
    private func colorToHex(_ color: UIColor) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r*255), Int(g*255), Int(b*255))
    }
}
