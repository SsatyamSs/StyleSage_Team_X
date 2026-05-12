import UIKit
 
class SectionBackgroundView: UICollectionReusableView {
 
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
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        layer.masksToBounds = false
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        applyGlassCard(self, cornerRadius: 20)
    }
}
