//  UndertoneViewController.swift
//  Updated: 6 skin tones covering all Fitzpatrick types
 
import UIKit
 
// MARK: - Undertone enum (4 tones — covers all skin types)
enum Undertone {
    case warm     // Golden, peachy, olive — suits earth tones
    case cool     // Pink, rosy, bluish   — suits jewel tones
    case neutral  // Balanced             — suits both warm & cool colours
    case deep     // Dark skin, any undertone — suits rich bold colours
}
 
extension Undertone {
    var storageValue: String {
        switch self {
        case .warm:    return "Warm"
        case .cool:    return "Cool"
        case .neutral: return "Neutral"
        case .deep:    return "Deep"
        }
    }
 
    var displayName: String {
        switch self {
        case .warm:    return "Warm"
        case .cool:    return "Cool"
        case .neutral: return "Neutral"
        case .deep:    return "Deep"
        }
    }
 
    // 3 swatch shades shown on each card
    var swatchColours: [UIColor] {
        switch self {
        case .warm:
            return [UIColor(hex: "#F5CBA7"), UIColor(hex: "#D4845A"), UIColor(hex: "#C4622D")]
        case .cool:
            return [UIColor(hex: "#F5E6E0"), UIColor(hex: "#D4B8B0"), UIColor(hex: "#B89090")]
        case .neutral:
            return [UIColor(hex: "#E8C9A0"), UIColor(hex: "#C8956C"), UIColor(hex: "#A0724A")]
        case .deep:
            return [UIColor(hex: "#7D4E2D"), UIColor(hex: "#5C2E10"), UIColor(hex: "#3A1A08")]
        }
    }
}
 
// MARK: - UndertoneViewController
class UndertoneViewController: UIViewController {
 
    // ── IBOutlets — connect your 4 existing cards in storyboard ──────────
    @IBOutlet weak var warmView:     UIView?
    @IBOutlet weak var coolView:     UIView?
    @IBOutlet weak var neutralView:  UIView?
    @IBOutlet weak var deepView:     UIView?
 
    @IBOutlet weak var continueButton: UIButton?
 
    var selectedUndertone: Undertone?
 
    // Map each view → its tone
    private var cardMap: [UIView: Undertone] = [:]
 
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
//        addOnboardingBackButton()
        setupCards()
        disableContinueButton()
 
        // If camera already detected a tone, pre-select it
        if let saved = UserDefaults.standard.string(forKey: "undertone"),
           let tone  = undertoneFromStorage(saved) {
            selectTone(tone, animated: false)
        }
    }
 
    // MARK: - Setup cards
    private func setupCards() {
        let pairs: [(UIView?, Undertone)] = [
            (warmView,    .warm),
            (coolView,    .cool),
            (neutralView, .neutral),
            (deepView,    .deep),
        ]
 
        for (optView, tone) in pairs {
            guard let view = optView else { continue }
            cardMap[view] = tone
            setupCard(view, tone: tone)
            view.isUserInteractionEnabled = true
            view.addGestureRecognizer(
                UITapGestureRecognizer(target: self, action: #selector(cardTapped(_:)))
            )
        }
    }
 
    private func setupCard(_ cardView: UIView, tone: Undertone) {
        cardView.layer.cornerRadius  = 20
        cardView.layer.masksToBounds = true
 
        // Build swatch row + label programmatically so storyboard only needs
        // plain UIViews — no extra outlets for swatches.
        // (If you already have swatch views in the storyboard XIB, remove this
        //  and set their backgroundColor directly instead.)
 
        cardView.subviews.forEach { $0.removeFromSuperview() }
 
        // Swatch container
        let swatchStack       = UIStackView()
        swatchStack.axis      = .horizontal
        swatchStack.spacing   = 6
        swatchStack.distribution = .fillEqually
        swatchStack.translatesAutoresizingMaskIntoConstraints = false
 
        for colour in tone.swatchColours {
            let swatch = UIView()
            swatch.backgroundColor    = colour
            swatch.layer.cornerRadius = 6
            swatch.widthAnchor.constraint(equalToConstant: 32).isActive  = true
            swatch.heightAnchor.constraint(equalToConstant: 32).isActive = true
            swatchStack.addArrangedSubview(swatch)
        }
 
        // Label
        let label           = UILabel()
        label.text          = tone.displayName
        label.textColor     = .white
        label.font          = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textAlignment = .center
 
        // Vertical stack inside card
        let stack       = UIStackView(arrangedSubviews: [swatchStack, label])
        stack.axis      = .vertical
        stack.spacing   = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
 
        cardView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
        ])
    }
 
    // MARK: - Tap
    @objc private func cardTapped(_ sender: UITapGestureRecognizer) {
        guard let tappedView = sender.view,
              let tone = cardMap[tappedView] else { return }
        selectTone(tone, animated: true)
    }
 
    private func selectTone(_ tone: Undertone, animated: Bool) {
        selectedUndertone = tone
 
        let allCards = Array(cardMap.keys)
 
        for card in allCards {
            let isSelected = cardMap[card] == tone
            card.layer.borderWidth = isSelected ? 2.5 : 0
            card.layer.borderColor = UIColor.white.cgColor
 
            if animated {
                UIView.animate(withDuration: 0.2) {
                    card.transform = isSelected
                        ? CGAffineTransform(scaleX: 1.05, y: 1.05)
                        : .identity
                }
            } else {
                card.transform = isSelected
                    ? CGAffineTransform(scaleX: 1.05, y: 1.05)
                    : .identity
            }
        }
        enableContinueButton()
    }
 
    // MARK: - Button States
    private func disableContinueButton() {
        continueButton?.isEnabled        = false
        continueButton?.backgroundColor  = UIColor.white.withAlphaComponent(0.12)
        continueButton?.setTitleColor(UIColor.white.withAlphaComponent(0.4), for: .normal)
        continueButton?.layer.cornerRadius = 25
        continueButton?.layer.borderWidth  = 1
        continueButton?.layer.borderColor  = UIColor.white.withAlphaComponent(0.2).cgColor
    }
 
    private func enableContinueButton() {
        continueButton?.isEnabled = true
        continueButton?.backgroundColor = .clear
        DispatchQueue.main.async {
            self.continueButton?.applyGlassEffect()
        }
    }
 
    // MARK: - Continue
    @IBAction func continueTapped(_ sender: UIButton) {
        guard let tone = selectedUndertone else { return }
        UserDefaults.standard.set(tone.storageValue, forKey: "undertone")
 
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(
            withIdentifier: "ResultViewController") as! ResultViewController
        vc.undertone = tone
        navigationController?.pushViewController(vc, animated: true)
    }
 
    // MARK: - Helper
    private func undertoneFromStorage(_ value: String) -> Undertone? {
        switch value {
        case "Warm":    return .warm
        case "Cool":    return .cool
        case "Neutral": return .neutral
        case "Deep":    return .deep
        default:        return nil
        }
    }
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}
 
// MARK: - UIColor hex helper
extension UIColor {
    convenience init(hex: String) {
        var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if h.hasPrefix("#") { h.removeFirst() }
        var rgb: UInt64 = 0
        Scanner(string: h).scanHexInt64(&rgb)
        let r = CGFloat((rgb >> 16) & 0xFF) / 255
        let g = CGFloat((rgb >>  8) & 0xFF) / 255
        let b = CGFloat( rgb        & 0xFF) / 255
        self.init(red: r, green: g, blue: b, alpha: 1)
    }
}
