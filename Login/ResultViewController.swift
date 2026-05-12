//
//  ResultViewController.swift
//  Login
//
//  Created by geu on 16/03/26.
//

import UIKit

class ResultViewController: UIViewController {
    var undertone: Undertone?
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var resultLabel: UILabel!
    
    @IBOutlet weak var color1: UIView!
    @IBOutlet weak var color2: UIView!
    @IBOutlet weak var color3: UIView!


    override func viewDidLoad() {
            super.viewDidLoad()
//            addOnboardingBackButton()
            setupPalette()
        }
     
        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            DispatchQueue.main.async { self.continueButton.applyGlassEffect() }
        }
     
        func setupPalette() {
            [color1, color2, color3].forEach {
                $0?.layer.cornerRadius = 12
                $0?.clipsToBounds = true
            }
     
            switch undertone {
            case .warm:
                resultLabel.text = "Your palette leans Warm ✨"
                color1.backgroundColor = UIColor(hex: "#C4622D") // Terracotta
                color2.backgroundColor = UIColor(hex: "#8A8645") // Olive
                color3.backgroundColor = UIColor(hex: "#D9A85B") // Camel
     
            case .cool:
                resultLabel.text = "Your palette leans Cool ✨"
                color1.backgroundColor = UIColor(hex: "#1A3880") // Navy
                color2.backgroundColor = UIColor(hex: "#6E2B6E") // Plum
                color3.backgroundColor = UIColor(hex: "#0F7A6A") // Emerald
     
            case .neutral:
                resultLabel.text = "Your palette leans Neutral ✨"
                color1.backgroundColor = UIColor(hex: "#C79696") // Dusty rose
                color2.backgroundColor = UIColor(hex: "#8D9E85") // Sage
                color3.backgroundColor = UIColor(hex: "#B8B4AD") // Warm grey
     
            case .deep:
                resultLabel.text = "Your palette leans Deep ✨"
                color1.backgroundColor = UIColor(hex: "#7A1225") // Burgundy
                color2.backgroundColor = UIColor(hex: "#1A5229") // Forest
                color3.backgroundColor = UIColor(hex: "#BF511A") // Burnt orange
     
            case .none:
                break
            }
        }
     
        @IBAction func continueTapped(_ sender: UIButton) {
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "ChooseBodyType")
            navigationController?.pushViewController(vc, animated: true)
        }
    
    @IBAction func backTapped(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
    }
     
    // MARK: - UIColor hex helper
     
//    extension UIColor {
//        convenience init(hex: String) {
//            var hexStr = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
//            if hexStr.hasPrefix("#") { hexStr.removeFirst() }
//            var rgb: UInt64 = 0
//            Scanner(string: hexStr).scanHexInt64(&rgb)
//            self.init(
//                red:   CGFloat((rgb >> 16) & 0xFF) / 255,
//                green: CGFloat((rgb >> 8)  & 0xFF) / 255,
//                blue:  CGFloat( rgb        & 0xFF) / 255,
//                alpha: 1.0
//            )
//        }
//    }
