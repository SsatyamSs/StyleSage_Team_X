//
//  GradientView.swift
//  end
//
//  Created by Udit Singh Bisht on 14/02/26.
//

import UIKit

class WardrobeGradientView: UIView {

        override class var layerClass: AnyClass {
            return CAGradientLayer.self
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            
            let gradient = layer as! CAGradientLayer
            gradient.colors = [
                UIColor(hex: 0x0B0B12).cgColor,
                UIColor(hex: 0x141021).cgColor,
                UIColor(hex: 0x4C1D95, alpha: 0.22).cgColor
            ]
            gradient.startPoint = CGPoint(x: 0, y: 0)
            gradient.endPoint = CGPoint(x: 1, y: 1)
        }
}
