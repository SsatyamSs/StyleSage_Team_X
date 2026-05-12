////
////  ViewController.swift
////  Login
////
////  Created by geu on 10/02/26.
////
//
//import UIKit
//
//class ViewController: UIViewController {
//
//    @IBOutlet weak var logoImageView: UIImageView!
//    @IBOutlet weak var appleButton: UIButton!
//    @IBOutlet weak var emailButton: UIButton!
//    @IBOutlet weak var privacyTextView: UITextView!
//    
//    
//    override func viewDidLayoutSubviews() {
//        super.viewDidLayoutSubviews()
//        
//        logoImageView.layer.cornerRadius = 25
//        
//        logoImageView.clipsToBounds = true
//        
//        appleButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
//        appleButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchCancel])
//
//        emailButton.addTarget(self, action: #selector(buttonPressed(_:)), for: .touchDown)
//        emailButton.addTarget(self, action: #selector(buttonReleased(_:)), for: [.touchUpInside, .touchCancel])
//        
//        let text = "By continuing, you agree to our Privacy Policy"
//        let attributed = NSMutableAttributedString(string: text)
//
//        // Default full text color (white)
//        attributed.addAttribute(
//            .foregroundColor,
//            value: UIColor.white.withAlphaComponent(0.7),
//            range: NSRange(location: 0, length: text.count)
//        )
//
//        // Center alignment
//        let paragraphStyle = NSMutableParagraphStyle()
//        paragraphStyle.alignment = .center
//
//        attributed.addAttribute(
//            .paragraphStyle,
//            value: paragraphStyle,
//            range: NSRange(location: 0, length: text.count)
//        )
//
//        // Make only "Privacy Policy" clickable
//        let range = (text as NSString).range(of: "Privacy Policy")
//        attributed.addAttribute(.link,
//                                value: "https://yourwebsite.com/privacy",
//                                range: range)
//
//        // Apply
//        privacyTextView.attributedText = attributed
//
//        // Style link separately
//        privacyTextView.linkTextAttributes = [
//            .foregroundColor: UIColor.white,
//            .underlineStyle: NSUnderlineStyle.single.rawValue
//        ]
//
//        // Ensure background is clear
//        privacyTextView.backgroundColor = .clear
//
//        
//    }
//    
//    
//    @objc func buttonPressed(_ sender: UIButton) {
//            addGradient(to: sender)
//
//            UIView.animate(withDuration: 0.1) {
//                sender.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
//            }
//        }
//
//    @objc func buttonReleased(_ sender: UIButton) {
//        removeGradient(from: sender)
//
//        UIView.animate(withDuration: 0.1) {
//            sender.transform = .identity
//        }
//    }
//    
//    
//    func addGradient(to button: UIButton) {
//            removeGradient(from: button)
//
//            let gradient = CAGradientLayer()
//            gradient.colors = [
//                UIColor(red: 120/255, green: 88/255, blue: 255/255, alpha: 1).cgColor,
//                UIColor(red: 170/255, green: 120/255, blue: 255/255, alpha: 1).cgColor
//            ]
//            gradient.startPoint = CGPoint(x: 0, y: 0)
//            gradient.endPoint = CGPoint(x: 1, y: 0)
//            gradient.frame = button.bounds
//            gradient.cornerRadius = 28
//            gradient.name = "gradientLayer"
//
//            button.layer.insertSublayer(gradient, at: 0)
//        }
//
//        func removeGradient(from button: UIButton) {
//            button.layer.sublayers?.removeAll(where: { $0.name == "gradientLayer" })
//        }
//
//
//}
//
import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(false, animated: false)
        
            logoImageView.layer.cornerRadius = 25
            logoImageView.clipsToBounds = true

            logoImageView.alpha = 0
            titleLabel.alpha = 0
            subtitleLabel.alpha = 0

            animateSplash()
    }

    func animateSplash() {

        UIView.animate(withDuration: 0.8, animations: {
            self.logoImageView.alpha = 1
            self.logoImageView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in

            UIView.animate(withDuration: 0.5) {
                self.titleLabel.alpha = 1
            }

            UIView.animate(withDuration: 0.5, delay: 0.3) {
                self.subtitleLabel.alpha = 1
            }
        }

        // Move to next screen after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.goToNextScreen()
        }
    }
    func goToNextScreen() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "Signin View Controller") as! SigninViewController
        
        navigationController?.pushViewController(vc, animated: true)
    }
}
