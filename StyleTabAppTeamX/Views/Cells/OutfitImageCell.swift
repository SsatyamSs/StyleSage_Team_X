import UIKit

final class OutfitImageCell: UICollectionViewCell {

    @IBOutlet weak var outfitImageView: UIImageView!
    @IBOutlet weak var leftButton: UIButton!
    @IBOutlet weak var rightButton: UIButton!

    var onNext: (() -> Void)?
    var onPrev: (() -> Void)?
    private var heightConstraints: [NSLayoutConstraint] = []

    override func awakeFromNib() {
        super.awakeFromNib()
        heightConstraints = collectHeightConstraints()

        outfitImageView.layer.cornerRadius = 20
        outfitImageView.clipsToBounds = true
        outfitImageView.backgroundColor = UIColor(white: 0.9, alpha: 1)
        outfitImageView.contentMode = .scaleAspectFit

        [leftButton, rightButton].forEach {
            $0?.backgroundColor = UIColor(white: 0.5, alpha: 0.7)
            $0?.layer.cornerRadius = 22
            $0?.tintColor = .systemBlue
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let targetHeight = contentView.bounds.height
        heightConstraints.forEach { $0.constant = targetHeight }
    }

    private func collectHeightConstraints() -> [NSLayoutConstraint] {
        var constraints = outfitImageView.constraints.filter { $0.firstAttribute == .height }

        if let container = outfitImageView.superview {
            constraints += container.constraints.filter {
                $0.firstAttribute == .height && ($0.firstItem as? UIView) === container
            }
        }

        return constraints
    }

    // 🔥 FINAL CONFIG
    func configure(
        clothingItems: [ClothingItem],
        currentIndex: Int,
        total: Int
    ) {

        if let combined = OutfitImageBuilder.build(from: clothingItems) {
            outfitImageView.image = combined
        } else {
            outfitImageView.image = UIImage(named: "placeholder")
        }

        leftButton.isHidden = currentIndex == 0
        rightButton.isHidden = currentIndex == total - 1
    }

    @IBAction func nextTapped() {
        onNext?()
    }

    @IBAction func prevTapped() {
        onPrev?()
    }
}
