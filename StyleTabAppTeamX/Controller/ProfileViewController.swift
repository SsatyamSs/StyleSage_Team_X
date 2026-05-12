import UIKit
import FirebaseAuth
 
final class ProfileViewController: UIViewController,
UIImagePickerControllerDelegate,
UINavigationControllerDelegate {
 
    // MARK: - Data Models
 
    private struct FitRecommendation {
        let fits: [String]
        let reason: String
    }
 
    private struct TonePalette {
        let colors: [UIColor]
    }
 
    // MARK: - Fit Recommendations (unchanged)
 
    private let fitRecommendations: [String: FitRecommendation] = [
        "Hourglass": FitRecommendation(
            fits: ["Fitted", "Tailored Fit", "Wrap Styles"],
            reason: "These fits follow the waist and keep the shoulders and hips visually balanced."
        ),
        "Rectangle": FitRecommendation(
            fits: ["Belted", "Peplum", "Layered"],
            reason: "These fits create waist definition and add shape without overwhelming a straighter frame."
        ),
        "Triangle": FitRecommendation(
            fits: ["A-Line", "Strong Shoulder", "Bootcut"],
            reason: "These fits draw the eye upward while giving the lower body a clean, balanced line."
        ),
        "Inverted": FitRecommendation(
            fits: ["V-Neck", "A-Line Skirt", "Wide-Leg"],
            reason: "These fits soften the shoulder line and add easy volume through the lower half."
        ),
        "Oval": FitRecommendation(
            fits: ["Empire", "Straight", "Open Jacket"],
            reason: "These fits lengthen the torso and skim the midsection without adding bulk."
        ),
        "Diamond": FitRecommendation(
            fits: ["Flowy", "Straight-Leg", "V-Neck"],
            reason: "These fits create vertical lines and balance the midsection with cleaner shoulders and legs."
        )
    ]
 
    // MARK: - Colour Palettes
    // 20 CLOTHING colours per undertone — 4 rows × 5 swatches in the grid
    // These are colours that SUIT each undertone, not skin colours
 
    private let tonePalettes: [String: TonePalette] = ProfileViewController.makeTonePalettes()
 
    // MARK: - UI Elements
 
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
 
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.backgroundColor = UIColor(white: 0.68, alpha: 1)
        iv.layer.cornerRadius = 70
        iv.layer.borderWidth = 2
        iv.layer.borderColor = UIColor(red: 0.76, green: 0.54, blue: 0.27, alpha: 1).cgColor
        iv.clipsToBounds = true
        iv.contentMode = .scaleAspectFill
        iv.image = UIImage(systemName: "camera")
        iv.tintColor = UIColor.black.withAlphaComponent(0.35)
        return iv
    }()
 
    private let addPhotoButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.setTitle("Add Photo", for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = .clear
        btn.layer.cornerRadius = 18
        return btn
    }()
 
    // MARK: - Lifecycle
 
    override func viewDidLoad() {
        super.viewDidLoad()
 
        view.backgroundColor = .black
        title = "Profile"
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]
        navigationController?.navigationBar.tintColor = .white
        navigationController?.navigationBar.barStyle = .black
 
        setupUI()
        profileImageView.image = UserImageManager.shared.loadImage()
            ?? UIImage(systemName: "camera")
        addPhotoButton.addTarget(self, action: #selector(addPhotoTapped), for: .touchUpInside)
    }
 
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        addPhotoButton.applyGlassEffect()
        applyPurpleButtonTheme(addPhotoButton, cornerRadius: 20)
    }
 
    // MARK: - UI Setup
 
    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
 
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.alignment = .fill
        contentStack.spacing = 22
        scrollView.addSubview(contentStack)
 
        let avatarWrap = UIView()
        avatarWrap.translatesAutoresizingMaskIntoConstraints = false
        avatarWrap.addSubview(profileImageView)
 
        contentStack.addArrangedSubview(avatarWrap)
        contentStack.addArrangedSubview(addPhotoButton)
        contentStack.setCustomSpacing(34, after: addPhotoButton)
 
        contentStack.addArrangedSubview(makePaletteSection())
        contentStack.addArrangedSubview(makeFitSection())
        contentStack.addArrangedSubview(makeLogoutButton())
 
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
 
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 46),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 28),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -28),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -36),
 
            avatarWrap.heightAnchor.constraint(equalToConstant: 144),
            profileImageView.centerXAnchor.constraint(equalTo: avatarWrap.centerXAnchor),
            profileImageView.centerYAnchor.constraint(equalTo: avatarWrap.centerYAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 140),
            profileImageView.heightAnchor.constraint(equalToConstant: 140),
 
            addPhotoButton.heightAnchor.constraint(equalToConstant: 50),
            addPhotoButton.widthAnchor.constraint(equalToConstant: 210),
            addPhotoButton.centerXAnchor.constraint(equalTo: contentStack.centerXAnchor)
        ])
    }
 
    // MARK: - Palette Section
 
    private func makePaletteSection() -> UIView {
        let tone = selectedTone()
        let palette = tonePalettes[tone] ?? tonePalettes["Neutral"]!
        let card = makeGlassCard()
 
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        card.contentView.addSubview(stack)
 
        stack.addArrangedSubview(makeHeadline("SKIN TONE: \(tone.uppercased())"))
        stack.addArrangedSubview(makeSubheadline("Clothing Colours That Suit You"))
        stack.addArrangedSubview(makePaletteGrid(colors: palette.colors))
 
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -18)
        ])
 
        return card
    }
 
    // MARK: - Palette Grid — 4 rows × 5 columns = 20 colours
 
    private func makePaletteGrid(colors: [UIColor]) -> UIView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 9
 
        let rows = 4
        let cols = 5
 
        for rowIndex in 0..<rows {
            let row = UIStackView()
            row.axis = .horizontal
            row.distribution = .fillEqually
            row.spacing = 9
 
            for colIndex in 0..<cols {
                let index = rowIndex * cols + colIndex
                guard index < colors.count else { break }
 
                let swatch = UIView()
                swatch.backgroundColor = colors[index]
                swatch.layer.cornerRadius = 8
                swatch.layer.borderWidth = 1
                swatch.layer.borderColor = UIColor.white.withAlphaComponent(0.08).cgColor
                row.addArrangedSubview(swatch)
            }
 
            row.heightAnchor.constraint(equalToConstant: 48).isActive = true
            grid.addArrangedSubview(row)
        }
 
        return grid
    }
 
    // MARK: - Fit Section
 
    private func makeFitSection() -> UIView {
        let bodyType = selectedBodyType()
        let recommendation = fitRecommendations[bodyType] ?? fitRecommendations["Hourglass"]!
        let card = makeGlassCard()
 
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 12
        card.contentView.addSubview(stack)
 
        stack.addArrangedSubview(makeHeadline("BODY TYPE: \(bodyType.uppercased())"))
        stack.addArrangedSubview(makeSubheadline("Best Fit"))
        let chips = makeFitChips(recommendation.fits)
        stack.addArrangedSubview(chips)
        stack.setCustomSpacing(20, after: chips)
 
        let separator = UIView()
        separator.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.heightAnchor.constraint(equalToConstant: 1).isActive = true
        stack.addArrangedSubview(separator)
 
        let reasonRow = UIStackView()
        reasonRow.axis = .horizontal
        reasonRow.alignment = .top
        reasonRow.spacing = 8
 
        let icon = UIImageView(image: UIImage(systemName: "tshirt"))
        icon.tintColor = UIColor(red: 0.72, green: 0.40, blue: 0.95, alpha: 1)
        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.widthAnchor.constraint(equalToConstant: 18).isActive = true
        icon.heightAnchor.constraint(equalToConstant: 18).isActive = true
 
        let reasonLabel = UILabel()
        reasonLabel.text = recommendation.reason
        reasonLabel.textColor = UIColor.white.withAlphaComponent(0.58)
        reasonLabel.font = .systemFont(ofSize: 13, weight: .regular)
        reasonLabel.numberOfLines = 0
 
        reasonRow.addArrangedSubview(icon)
        reasonRow.addArrangedSubview(reasonLabel)
        stack.addArrangedSubview(reasonRow)
 
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -18)
        ])
 
        return card
    }
 
    // MARK: - Logout Button
 
    private func makeLogoutButton() -> UIView {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Log Out", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.8, green: 0.2, blue: 0.2, alpha: 0.7)
        button.layer.cornerRadius = 14
        button.heightAnchor.constraint(equalToConstant: 52).isActive = true
        button.addTarget(self, action: #selector(logoutTapped), for: .touchUpInside)
        return button
    }
 
    @objc private func logoutTapped() {
        let alert = UIAlertController(
            title: "Log Out",
            message: "Are you sure you want to log out?",
            preferredStyle: .alert)
 
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
 
        alert.addAction(UIAlertAction(title: "Log Out", style: .destructive) { [weak self] _ in
            do {
                try Auth.auth().signOut()
//                let sb    = UIStoryboard(name: "Main", bundle: nil)
//                let login = sb.instantiateViewController(withIdentifier: "SigninViewController")
//                let nav   = UINavigationController(rootViewController: login)
//                nav.isNavigationBarHidden  = true
//                nav.modalPresentationStyle = .fullScreen
//                self?.present(nav, animated: true)
                let sb = UIStoryboard(name: "Main", bundle: nil)

                let login = sb.instantiateViewController(

                    withIdentifier: "SigninViewController"

                )

                let nav = UINavigationController(rootViewController: login)

                nav.isNavigationBarHidden = false

                // 🔥 ROOT CHANGE

                if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {

                    

                    sceneDelegate.window?.rootViewController = nav

                    

                    sceneDelegate.window?.makeKeyAndVisible()

                }
            } catch {
                print("Logout failed: \(error)")
            }
        })
        present(alert, animated: true)
    }
 
    // MARK: - Helpers
 
    private func makeGlassCard() -> GlassEffectView {
        let card = GlassEffectView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.configure(style: .rounded(18), shadow: true)
        applyPurpleCardTheme(card)
        return card
    }

    private func applyPurpleCardTheme(_ card: GlassEffectView) {
        card.backgroundColor = UIColor(red: 0.12, green: 0.05, blue: 0.22, alpha: 0.82)
        card.contentView.backgroundColor = UIColor(red: 0.24, green: 0.08, blue: 0.44, alpha: 0.22)
        card.layer.borderWidth = 1.2
        card.layer.borderColor = UIColor(red: 0.66, green: 0.29, blue: 0.97, alpha: 0.52).cgColor
        card.layer.shadowColor = UIColor(red: 0.66, green: 0.29, blue: 0.97, alpha: 1).cgColor
        card.layer.shadowOpacity = 0.18
        card.layer.shadowRadius = 16
        card.layer.shadowOffset = CGSize(width: 0, height: 8)
    }

    private func applyPurpleButtonTheme(_ button: UIButton, cornerRadius: CGFloat) {
        button.backgroundColor = UIColor(red: 0.25, green: 0.10, blue: 0.45, alpha: 0.72)
        button.subviews
            .filter { $0.tag == 999 }
            .forEach { $0.backgroundColor = UIColor(red: 0.36, green: 0.12, blue: 0.68, alpha: 0.32) }
        button.layer.cornerRadius = cornerRadius
        button.layer.borderWidth = 1.2
        button.layer.borderColor = UIColor(red: 0.66, green: 0.29, blue: 0.97, alpha: 0.54).cgColor
        button.layer.shadowColor = UIColor(red: 0.66, green: 0.29, blue: 0.97, alpha: 1).cgColor
        button.layer.shadowOpacity = 0.18
        button.layer.shadowRadius = 12
        button.layer.shadowOffset = CGSize(width: 0, height: 6)
        button.setTitleColor(.white, for: .normal)
    }
 
    private func makeHeadline(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.white.withAlphaComponent(0.82)
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.numberOfLines = 0
        return label
    }
 
    private func makeSubheadline(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.white.withAlphaComponent(0.58)
        label.font = .systemFont(ofSize: 14, weight: .medium)
        return label
    }
 
    private func makeFitChips(_ fits: [String]) -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .leading
        row.spacing = 8
        row.distribution = .fillProportionally
 
        fits.forEach { fit in
            let label = PaddingLabel(insets: UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12))
            label.text = fit
            label.textColor = UIColor.white.withAlphaComponent(0.84)
            label.font = .systemFont(ofSize: 13, weight: .medium)
            label.backgroundColor = UIColor(red: 0.46, green: 0.26, blue: 0.64, alpha: 0.45)
            label.layer.cornerRadius = 8
            label.layer.borderWidth = 1
            label.layer.borderColor = UIColor(red: 0.78, green: 0.45, blue: 0.98, alpha: 0.28).cgColor
            label.clipsToBounds = true
            row.addArrangedSubview(label)
        }
 
        return row
    }
 
    private func selectedTone() -> String {
        let raw = UserDefaults.standard.string(forKey: "undertone") ?? "Neutral"
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).capitalized
        return tonePalettes.keys.contains(normalized) ? normalized : "Neutral"
    }
 
    private func selectedBodyType() -> String {
        let raw = UserDefaults.standard.string(forKey: "bodyType") ?? "Hourglass"
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).capitalized
        return fitRecommendations.keys.contains(normalized) ? normalized : "Hourglass"
    }

    private static func makeTonePalettes() -> [String: TonePalette] {
        let warm = TonePalette(colors: makeColors(from: [
            "#C4622D", "#8A8645", "#D9A85B", "#BF4A1A", "#C9A028",
            "#6B3A2A", "#E8C97A", "#A0522D", "#556B2F", "#D2691E",
            "#E8A020", "#9B2D1F", "#7A6028", "#B5651D", "#4A3728",
            "#F4A460", "#CD853F", "#8B4513", "#DAA520", "#6B4F3A"
        ]))

        let cool = TonePalette(colors: makeColors(from: [
            "#1A3880", "#6E2B6E", "#0F7A6A", "#4A5FA8", "#8B0000",
            "#2E4A6B", "#6A5ACD", "#3D7A6B", "#C9A0B8", "#4B0082",
            "#F0F0F5", "#B0C4DE", "#778899", "#E6E6FA", "#708090",
            "#191970", "#9400D3", "#20B2AA", "#C71585", "#483D8B"
        ]))

        let neutral = TonePalette(colors: makeColors(from: [
            "#C79696", "#8D9E85", "#B8B4AD", "#5F7A7A", "#D4A5A5",
            "#8C7B6B", "#6B8E8E", "#A89080", "#7A9A7A", "#C4B5A0",
            "#2F4F4F", "#696969", "#A0785A", "#708070", "#D2B48C",
            "#BC8F8F", "#8FBC8F", "#F5DEB3", "#9E9E7E", "#5C6B5E"
        ]))

        let deep = TonePalette(colors: makeColors(from: [
            "#7A1225", "#1A5229", "#BF511A", "#1A3880", "#C9A028",
            "#4B0082", "#8B0000", "#2E4A2E", "#D4AF37", "#6B0F1A",
            "#F2E3C6", "#0A2342", "#3B1F0D", "#5C3317", "#006400",
            "#800020", "#FF8C00", "#008080", "#9932CC", "#B8860B"
        ]))

        return [
            "Warm": warm,
            "Cool": cool,
            "Neutral": neutral,
            "Deep": deep
        ]
    }

    private static func makeColors(from hexValues: [String]) -> [UIColor] {
        hexValues.map { color(hex: $0) }
    }

    private static func color(hex: String) -> UIColor {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if value.hasPrefix("#") {
            value.removeFirst()
        }

        var rgb: UInt64 = 0
        Scanner(string: value).scanHexInt64(&rgb)
        return UIColor(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1.0
        )
    }
 
    // MARK: - Photo Picker
 
    @objc private func addPhotoTapped() {
        let alert = UIAlertController(
                title: "Add Profile Photo",
                message: nil,             // ✅ Remove tips entirely
                preferredStyle: .actionSheet
            )
            alert.addAction(UIAlertAction(title: "Take Photo", style: .default) { _ in
                self.openCamera()
            })
            alert.addAction(UIAlertAction(title: "Choose from Gallery", style: .default) { _ in
                self.openGallery()
            })
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            present(alert, animated: true)
        }
 
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else { return }
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
        present(picker, animated: true)
    }
 
    private func openGallery() {
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        present(picker, animated: true)
    }
 
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        picker.dismiss(animated: true)
        if let image = info[.originalImage] as? UIImage {
            profileImageView.image = image
            UserImageManager.shared.saveImage(image)
        }
    }
 
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}
 
// MARK: - PaddingLabel
 
private final class PaddingLabel: UILabel {
    private let insets: UIEdgeInsets
 
    init(insets: UIEdgeInsets) {
        self.insets = insets
        super.init(frame: .zero)
    }
 
    required init?(coder: NSCoder) {
        self.insets = .zero
        super.init(coder: coder)
    }
 
    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }
 
    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width:  size.width  + insets.left + insets.right,
            height: size.height + insets.top  + insets.bottom
        )
    }
}
 
