//
//  UIButtonactivates.swift
//  Login
//
//  Created by Pranjal Raturi on 20/03/26.
//

import UIKit

extension UIButton {
    
    func disableStyle() {
        self.isEnabled = false
        
        self.subviews.forEach {
            if $0 is UIVisualEffectView {
                $0.removeFromSuperview()
            }
        }
        
        self.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        self.setTitleColor(UIColor.white.withAlphaComponent(0.4), for: .normal)
        
        self.layer.borderWidth = 1
        self.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
    }
    
    func enableStyle() {
        self.isEnabled = true
        self.backgroundColor = .clear
        
        DispatchQueue.main.async {
            self.applyGlassEffect()
        }
    }
}
