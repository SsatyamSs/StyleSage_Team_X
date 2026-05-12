import UIKit


extension UIButton {

    func applyGlassEffect() {

        // Prevent duplicate blur
        if self.subviews.contains(where: { $0.tag == 999 }) {
            return
        }

        self.backgroundColor = .clear

        let blurEffect = UIBlurEffect(style: .systemUltraThinMaterialLight)
        let blurView = UIVisualEffectView(effect: blurEffect)
        
        blurView.frame = self.bounds
        blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        blurView.layer.cornerRadius = 20
        blurView.clipsToBounds = true
        blurView.isUserInteractionEnabled = false
        blurView.tag = 999   // 🔥 identify it

        self.insertSubview(blurView, at: 0)

        // Rounded corners
        self.layer.cornerRadius = 20
        self.clipsToBounds = true

        // Clean border (no double)
        self.layer.borderWidth = 1
        self.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor

        // Title
        self.setTitleColor(.white, for: .normal)
    }
    
    func addPressAnimation() {

        self.addTarget(self, action: #selector(pressDown), for: .touchDown)
        self.addTarget(self, action: #selector(pressUp), for: [.touchUpInside, .touchCancel, .touchDragExit])
    }

    @objc private func pressDown() {
        UIView.animate(withDuration: 0.15,
                       delay: 0,
                       options: [.curveEaseIn],
                       animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.85
        })
    }

    @objc private func pressUp() {
        UIView.animate(withDuration: 0.2,
                       delay: 0,
                       options: [.curveEaseOut],
                       animations: {
            self.transform = .identity
            self.alpha = 1
        })
    }
    
    func applySelectedStyle() {

        // remove gradient (selected = solid feel)
        self.layer.sublayers?.removeAll(where: { $0.name == "gradientLayer" })

        self.backgroundColor = UIColor.white.withAlphaComponent(0.25)

        self.layer.borderColor = UIColor.white.cgColor
        self.layer.borderWidth = 2

        self.layer.shadowColor = UIColor.white.cgColor
        self.layer.shadowOpacity = 0.5
        self.layer.shadowRadius = 10
    }

    func applyUnselectedStyle() {

        self.backgroundColor = .clear

        self.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        self.layer.borderWidth = 1

        self.layer.shadowOpacity = 0

        // bring back gradient
        self.applyPurpleGradient()
    }
    
    func applyPurpleGradient() {

        // Remove old gradient
        self.layer.sublayers?.removeAll(where: { $0.name == "gradientLayer" })

        let gradient = CAGradientLayer()
        gradient.name = "gradientLayer"
        gradient.frame = self.bounds
        gradient.cornerRadius = self.bounds.height / 2

        gradient.colors = [
            UIColor(red: 120/255, green: 80/255, blue: 200/255, alpha: 0.25).cgColor,
            UIColor(red: 90/255, green: 60/255, blue: 180/255, alpha: 0.15).cgColor
        ]

        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)

        self.layer.insertSublayer(gradient, at: 0)
    }
}
