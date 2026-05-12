
import UIKit

class OutfitImageBuilder {

    static func build(from items: [ClothingItem]) -> UIImage? {

        guard !items.isEmpty else { return nil }

        let canvasWidth: CGFloat = 300
        let targetWidth: CGFloat = 160
        let spacing: CGFloat = -40   // overlap same as before
        let topPadding: CGFloat = 30

        let sorted = items.sorted { order($0.category) < order($1.category) }

        // 🔥 STEP 1: LOAD IMAGES + CALCULATE HEIGHT
        var images: [UIImage] = []
        var totalHeight: CGFloat = topPadding

        for item in sorted {

            var image: UIImage?

            if item.imageName.contains(".png") {
                image = ImageStorage.loadImage(named: item.imageName)
            }

            if image == nil {
                image = UIImage(named: item.imageName)
            }

            if let img = image {
                images.append(img)

                let aspect = img.size.height / img.size.width
                let height = targetWidth * aspect

                totalHeight += height + spacing
            }
        }

        // 🔥 STEP 2: CREATE DYNAMIC CANVAS
        let canvasSize = CGSize(width: canvasWidth, height: totalHeight)

        let renderer = UIGraphicsImageRenderer(size: canvasSize)

        return renderer.image { context in

            let cg = context.cgContext

            // background
            cg.setFillColor(UIColor.clear.cgColor)
            cg.fill(CGRect(origin: .zero, size: canvasSize))

            // 🔥 STEP 3: DRAW IMAGES
            var yOffset: CGFloat = topPadding

            for img in images {

                let aspect = img.size.height / img.size.width
                let height = targetWidth * aspect

                let x = (canvasWidth - targetWidth) / 2

                let rect = CGRect(
                    x: x,
                    y: yOffset,
                    width: targetWidth,
                    height: height
                )

                img.draw(in: rect)

                yOffset += height + spacing
            }
        }
    }

    private static func order(_ category: CategoryType) -> Int {
        switch category {
        case .upper: return 0
        case .bottoms: return 1
        case .shoes: return 2
        default: return 3
        }
    }
}
