//
//  CardStyle.swift
//  end
//
//  Created by geu on 28/03/26.
//
//  CardStyle.swift
//  end

import UIKit

struct WardrobeTheme {
    static func isDark(_ trait: UITraitCollection) -> Bool {
        true
    }

    static func background(_ trait: UITraitCollection) -> UIColor {
        UIColor(red: 0.01, green: 0.01, blue: 0.04, alpha: 1)
    }

    static func secondaryBackground(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x141021)
    }

    static func card(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x2A1E5C)
    }

    static func elevatedCard(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x141021)
    }

    static func cardBorder(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0xA855F7)
    }

    static func title(_ trait: UITraitCollection) -> UIColor {
        .white
    }

    static func subtitle(_ trait: UITraitCollection) -> UIColor {
        UIColor.white.withAlphaComponent(0.65)
    }

    static func accent(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0xA855F7)
    }

    static func accentSoft(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x7C3AED)
    }

    static func controlFill(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x1A1333)
    }

    static func searchFill(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x1A1333)
    }

    static func shadow(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0xA855F7)
    }

    static func destructive(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0xA855F7)
    }

    static func success(_ trait: UITraitCollection) -> UIColor {
        UIColor(hex: 0x7C3AED)
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

func applyWardrobeScreenBackground(to view: UIView) {
    let baseName = "wardrobeFuturisticBaseGradient"
    let glowName = "wardrobeFuturisticRadialGlow"
    view.backgroundColor = WardrobeTheme.background(view.traitCollection)
    view.layer.sublayers?
        .filter { $0.name == baseName || $0.name == glowName }
        .forEach { $0.removeFromSuperlayer() }
}

func applyWardrobeCardGradient(_ view: UIView, cornerRadius: CGFloat = 20) {
    let fillName = "wardrobeFuturisticCardGradient"
    view.backgroundColor = UIColor(hex: 0x100A20)
    view.layer.cornerRadius = cornerRadius
    view.layer.cornerCurve = .continuous
    view.layer.masksToBounds = true
    view.clipsToBounds = true
    view.layer.shadowOpacity = 0
    view.layer.shadowRadius = 0
    view.layer.shadowOffset = .zero
    view.layer.shadowColor = UIColor.clear.cgColor
    view.layer.shadowPath = nil
    view.layer.borderWidth = 1
    view.layer.borderColor = WardrobeTheme.cardBorder(view.traitCollection).withAlphaComponent(0.34).cgColor

    guard view.bounds.width > 0, view.bounds.height > 0 else { return }

    let gradient: CAGradientLayer
    if let existing = view.layer.sublayers?.first(where: { $0.name == fillName }) as? CAGradientLayer {
        gradient = existing
    } else {
        gradient = CAGradientLayer()
        gradient.name = fillName
        view.layer.insertSublayer(gradient, at: 0)
    }

    gradient.frame = view.bounds
    gradient.cornerRadius = cornerRadius
    gradient.colors = [
        UIColor(hex: 0x24103E, alpha: 0.92).cgColor,
        UIColor(hex: 0x100A20, alpha: 0.98).cgColor,
        UIColor(hex: 0x0B0718, alpha: 1).cgColor
    ]
    gradient.locations = [0.0, 0.52, 1.0]
    gradient.startPoint = CGPoint(x: 0, y: 0)
    gradient.endPoint = CGPoint(x: 1, y: 1)
}

func applyPurpleGlow(_ view: UIView, cornerRadius: CGFloat) {
    let gradientName = "wardrobePurpleGlowGradient"
    let shadowColor = WardrobeTheme.shadow(view.traitCollection).cgColor
    guard view.bounds.width > 0, view.bounds.height > 0 else { return }

    view.layer.cornerRadius = cornerRadius
    view.layer.cornerCurve = .continuous
    view.layer.masksToBounds = false
    view.layer.shadowColor = shadowColor
    view.layer.shadowOpacity = 0.28
    view.layer.shadowRadius = 16
    view.layer.shadowOffset = CGSize(width: 0, height: 7)
    view.layer.shadowPath = UIBezierPath(
        roundedRect: view.bounds,
        cornerRadius: cornerRadius
    ).cgPath

    let gradient: CAGradientLayer
    if let existing = view.layer.sublayers?.first(where: { $0.name == gradientName }) as? CAGradientLayer {
        gradient = existing
    } else {
        gradient = CAGradientLayer()
        gradient.name = gradientName
        view.layer.addSublayer(gradient)
    }

    gradient.frame = view.bounds
    gradient.colors = [
        UIColor(hex: 0xA855F7).cgColor,
        UIColor(hex: 0x7C3AED).cgColor,
        UIColor(hex: 0xA855F7).cgColor
    ]
    gradient.startPoint = CGPoint(x: 0.0, y: 0.2)
    gradient.endPoint = CGPoint(x: 1.0, y: 0.8)

    let mask = CAShapeLayer()
    let lineWidth: CGFloat = 1.4
    let outer = UIBezierPath(roundedRect: view.bounds, cornerRadius: cornerRadius)
    let inner = UIBezierPath(
        roundedRect: view.bounds.insetBy(dx: lineWidth, dy: lineWidth),
        cornerRadius: max(0, cornerRadius - lineWidth)
    )
    outer.append(inner.reversing())
    mask.path = outer.cgPath
    mask.fillRule = .evenOdd
    gradient.mask = mask
}

func applyPurpleGlowOverlay(_ view: UIView, cornerRadius: CGFloat) {
    view.backgroundColor = .clear
    view.layer.borderWidth = 0
    applyPurpleGlow(view, cornerRadius: cornerRadius)
    view.layer.shadowOpacity = 0
    view.layer.shadowRadius = 0
    view.layer.shadowOffset = .zero
    view.layer.shadowColor = UIColor.clear.cgColor
    view.layer.shadowPath = nil
}

func applyGlassCard(_ view: UIView, cornerRadius: CGFloat = 16) {
    let fillName = "wardrobeNativePurpleCardGradient"
    view.backgroundColor = UIColor(hex: 0x100A20)
    view.layer.cornerRadius = cornerRadius
    view.layer.cornerCurve = .continuous
    view.layer.borderWidth = 1
    view.layer.borderColor = UIColor(hex: 0xA855F7, alpha: 0.42).cgColor
    view.layer.masksToBounds = true
    view.clipsToBounds = true
    view.layer.shadowOpacity = 0
    view.layer.shadowRadius = 0
    view.layer.shadowOffset = .zero
    view.layer.shadowColor = UIColor.clear.cgColor
    view.layer.shadowPath = nil
    view.layer.sublayers?
        .filter { $0.name == "wardrobePurpleGlowGradient" || $0.name == "wardrobeStatsFillGradient" }
        .forEach { $0.removeFromSuperlayer() }

    guard view.bounds.width > 0, view.bounds.height > 0 else { return }

    let gradient: CAGradientLayer
    if let existing = view.layer.sublayers?.first(where: { $0.name == fillName }) as? CAGradientLayer {
        gradient = existing
    } else {
        gradient = CAGradientLayer()
        gradient.name = fillName
        view.layer.insertSublayer(gradient, at: 0)
    }

    gradient.frame = view.bounds
    gradient.cornerRadius = cornerRadius
    gradient.colors = [
        UIColor(hex: 0x24103E, alpha: 0.92).cgColor,
        UIColor(hex: 0x100A20, alpha: 0.98).cgColor,
        UIColor(hex: 0x0B0718, alpha: 1).cgColor
    ]
    gradient.locations = [0.0, 0.52, 1.0]
    gradient.startPoint = CGPoint(x: 0, y: 0)
    gradient.endPoint = CGPoint(x: 1, y: 1)
}

func applyContainedGlassCard(_ view: UIView, cornerRadius: CGFloat = 16) {
    applyGlassCard(view, cornerRadius: cornerRadius)
    view.layer.shadowOpacity = 0
    view.layer.shadowRadius = 0
    view.layer.shadowOffset = .zero
    view.layer.shadowColor = UIColor.clear.cgColor
    view.layer.shadowPath = nil
}

func applyStatsGradientCard(_ view: UIView, cornerRadius: CGFloat = 16) {
    let fillName = "wardrobeStatsFillGradient"
    view.backgroundColor = UIColor(hex: 0x100A20)
    view.layer.cornerRadius = cornerRadius
    view.layer.cornerCurve = .continuous
    view.layer.masksToBounds = true
    view.clipsToBounds = true
    view.layer.shadowOpacity = 0
    view.layer.shadowRadius = 0
    view.layer.shadowOffset = .zero
    view.layer.shadowColor = UIColor.clear.cgColor
    view.layer.shadowPath = nil
    view.layer.borderWidth = 1
    view.layer.borderColor = UIColor(hex: 0xA855F7, alpha: 0.42).cgColor
    view.layer.sublayers?
        .filter { $0.name == "wardrobePurpleGlowGradient" || $0.name == "wardrobeNativePurpleCardGradient" }
        .forEach { $0.removeFromSuperlayer() }

    guard view.bounds.width > 0, view.bounds.height > 0 else { return }

    let gradient: CAGradientLayer
    if let existing = view.layer.sublayers?.first(where: { $0.name == fillName }) as? CAGradientLayer {
        gradient = existing
    } else {
        gradient = CAGradientLayer()
        gradient.name = fillName
        view.layer.insertSublayer(gradient, at: 0)
    }

    gradient.frame = view.bounds
    gradient.cornerRadius = cornerRadius
    gradient.colors = [
        UIColor(hex: 0x24103E, alpha: 0.92).cgColor,
        UIColor(hex: 0x100A20, alpha: 0.98).cgColor,
        UIColor(hex: 0x0B0718, alpha: 1).cgColor
    ]
    gradient.locations = [0.0, 0.52, 1.0]
    gradient.startPoint = CGPoint(x: 0, y: 0)
    gradient.endPoint = CGPoint(x: 1, y: 1)
}
