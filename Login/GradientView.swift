
import UIKit

class GradientView: UIView {

    override class var layerClass: AnyClass {
        return CAGradientLayer.self
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        
        let gradient = layer as! CAGradientLayer
        
        gradient.colors = [
            UIColor.black.cgColor,
            UIColor(red: 78/255, green: 44/255, blue: 133/255, alpha: 1).cgColor
        ]
//        
//        gradient.colors = [
//            UIColor(red: 60/255, green: 35/255, blue: 120/255, alpha: 1).cgColor,
//            UIColor(red: 140/255, green: 100/255, blue: 255/255, alpha: 1).cgColor
//        ]
        
        // Vertical gradient
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
    }
}
