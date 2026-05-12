//
//  GlassEffectView.swift
//  nbw
//
//  Created by Sumit Kumar on 10/03/26.
//

import UIKit

@MainActor
final class GlassEffectView: UIView {

    enum VisualStyle {
        case capsule
        case circle
        case rounded(CGFloat)
    }

    private let effectView = UIVisualEffectView()
    private let contentHost = UIView()
    private let borderLayer = CAShapeLayer()
    private let sheenLayer = CAGradientLayer()

    private var currentStyle: VisualStyle = .capsule
    private var isPressed = false

    var contentView: UIView { contentHost }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        isOpaque = false
        clipsToBounds = false
        layer.cornerCurve = .continuous
        layer.masksToBounds = false

        effectView.translatesAutoresizingMaskIntoConstraints = false
        effectView.backgroundColor = .clear
        effectView.clipsToBounds = true
        effectView.layer.cornerCurve = .continuous

        contentHost.translatesAutoresizingMaskIntoConstraints = false
        contentHost.backgroundColor = .clear
        contentHost.clipsToBounds = false

        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.lineWidth = 1.0
        borderLayer.contentsScale = traitCollection.displayScale

        sheenLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        sheenLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        sheenLayer.locations = [0.0, 0.34, 1.0]
        sheenLayer.colors = [
            UIColor.white.withAlphaComponent(0.18).cgColor,
            UIColor.white.withAlphaComponent(0.05).cgColor,
            UIColor.clear.cgColor
        ]

        addSubview(effectView)
        effectView.contentView.addSubview(contentHost)

        layer.addSublayer(borderLayer)
        layer.addSublayer(sheenLayer)

        NSLayoutConstraint.activate([
            effectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            effectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            effectView.topAnchor.constraint(equalTo: topAnchor),
            effectView.bottomAnchor.constraint(equalTo: bottomAnchor),

            contentHost.leadingAnchor.constraint(equalTo: effectView.contentView.leadingAnchor),
            contentHost.trailingAnchor.constraint(equalTo: effectView.contentView.trailingAnchor),
            contentHost.topAnchor.constraint(equalTo: effectView.contentView.topAnchor),
            contentHost.bottomAnchor.constraint(equalTo: effectView.contentView.bottomAnchor)
        ])

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.12
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 6)

        registerForColorAppearanceChangesIfNeeded()

        applyEffect(animated: false)
        updateResolvedColors()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let radius: CGFloat
        switch currentStyle {
        case .capsule:
            radius = bounds.height / 2
        case .circle:
            radius = min(bounds.width, bounds.height) / 2
        case .rounded(let value):
            radius = min(value, min(bounds.width, bounds.height) / 2)
        }

        layer.cornerRadius = radius
        effectView.layer.cornerRadius = radius
        contentHost.layer.cornerRadius = radius

        let path = UIBezierPath(roundedRect: bounds, cornerRadius: radius).cgPath

        borderLayer.frame = bounds
        borderLayer.path = path

        sheenLayer.frame = bounds
        sheenLayer.cornerRadius = radius

        layer.shadowPath = path
    }

    func configure(style: VisualStyle = .capsule, shadow: Bool = true) {
        currentStyle = style
        layer.shadowOpacity = shadow ? (isPressed ? 0.06 : 0.12) : 0
        setNeedsLayout()
    }

    func applyEffect(animated: Bool = true) {
        let apply = {
            if #available(iOS 26.0, *) {
                self.effectView.effect = UIGlassEffect()
            } else {
                let style: UIBlurEffect.Style =
                    self.traitCollection.userInterfaceStyle == .dark
                    ? .systemThinMaterialDark
                    : .systemThinMaterialLight
                self.effectView.effect = UIBlurEffect(style: style)
            }
        }

        if animated {
            UIView.animate(
                withDuration: 0.22,
                delay: 0,
                options: [.beginFromCurrentState, .allowUserInteraction]
            ) {
                apply()
            }
        } else {
            apply()
        }
    }

    func setPressed(_ pressed: Bool, animated: Bool = true) {
        guard pressed != isPressed else { return }
        isPressed = pressed

        let scale: CGFloat = pressed ? 0.94 : 1.0
        let shadowOpacity: Float = pressed ? 0.06 : 0.12
        let sheenOpacity: Float = pressed ? 0.45 : 1.0

        let changes = {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
            self.layer.shadowOpacity = shadowOpacity
            self.sheenLayer.opacity = sheenOpacity
        }

        if animated {
            UIView.animate(
                withDuration: pressed ? 0.10 : 0.18,
                delay: 0,
                usingSpringWithDamping: 0.86,
                initialSpringVelocity: 0,
                options: [.beginFromCurrentState, .allowUserInteraction]
            ) {
                changes()
            }
        } else {
            changes()
        }
    }

    func pulse() {
        UIView.animate(
            withDuration: 0.14,
            delay: 0,
            options: [.beginFromCurrentState, .allowUserInteraction]
        ) {
            self.transform = CGAffineTransform(scaleX: 1.03, y: 1.03)
        } completion: { _ in
            UIView.animate(
                withDuration: 0.18,
                delay: 0,
                usingSpringWithDamping: 0.82,
                initialSpringVelocity: 0,
                options: [.beginFromCurrentState, .allowUserInteraction]
            ) {
                self.transform = .identity
            }
        }
    }

    private func updateResolvedColors() {
        let borderColor = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor.white.withAlphaComponent(0.16)
                : UIColor.white.withAlphaComponent(0.28)
        }

        let sheenStart = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor.white.withAlphaComponent(0.18)
                : UIColor.white.withAlphaComponent(0.30)
        }

        let sheenMid = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor.white.withAlphaComponent(0.05)
                : UIColor.white.withAlphaComponent(0.10)
        }

        borderLayer.strokeColor = borderColor.resolvedColor(with: traitCollection).cgColor
        sheenLayer.colors = [
            sheenStart.resolvedColor(with: traitCollection).cgColor,
            sheenMid.resolvedColor(with: traitCollection).cgColor,
            UIColor.clear.cgColor
        ]

        if #unavailable(iOS 26.0) {
            applyEffect(animated: false)
        }
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        updateResolvedColors()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        updateResolvedColors()
    }

    private func registerForColorAppearanceChangesIfNeeded() {
        if #available(iOS 17.0, *) {
            registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) {
                (self: Self, _) in
                self.updateResolvedColors()
            }
        }
    }
}
