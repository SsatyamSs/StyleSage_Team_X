import UIKit

final class TryOnViewController: UIViewController {
    
    var resultImage: UIImage?
    var userTemplateImage: UIImage?
    var garmentImage: UIImage?

    @IBOutlet weak var collectionView: UICollectionView!

    enum Item {
        case image
        case button(String)
    }

    private let items: [Item] = [
        .image,
        .button("Save Outfit")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .black
        title = title ?? "Try On"

        setupCollection()
        setupCloseButton()
        
       
    }

    private func setupCollection() {
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .black

        collectionView.register(
            UINib(nibName: "OutfitImageCell", bundle: nil),
            forCellWithReuseIdentifier: "OutfitImageCell"
        )

        collectionView.register(
            UINib(nibName: "PrimaryButtonCell", bundle: nil),
            forCellWithReuseIdentifier: "PrimaryButtonCell"
        )

        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 20
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 32, right: 16)

        collectionView.collectionViewLayout = layout
    }

    private func setupCloseButton() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeScreen)
        )
    }

    @objc private func closeScreen() {
        dismiss(animated: true)
    }
}

// MARK: - CollectionView

extension TryOnViewController: UICollectionViewDataSource,
                              UICollectionViewDelegate,
                              UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        switch items[indexPath.item] {
            
        case .image:
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "OutfitImageCell",
                for: indexPath
            ) as! OutfitImageCell

            if let resultImage = resultImage {
                cell.outfitImageView.image = resultImage
            } else if let previewImage = buildPreviewImage() {
                cell.outfitImageView.image = previewImage
            } else if let userTemplateImage = userTemplateImage {
                cell.outfitImageView.image = userTemplateImage
            } else {
                cell.outfitImageView.image = UIImage(named: "placeholder")
            }

            cell.leftButton.isHidden = true
            cell.rightButton.isHidden = true

            return cell

        case .button(let title):
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "PrimaryButtonCell",
                for: indexPath
            ) as! PrimaryButtonCell

            cell.configure(title: title, style: .primary)

            cell.onTap = { [weak self] in
                self?.closeToStyleTab()
            }

            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {

        let width = collectionView.bounds.width - 32

        switch items[indexPath.item] {
        case .image:
            return CGSize(width: width, height: 560)
        case .button:
            return CGSize(width: width, height: 60)
        }
    }
}

private extension TryOnViewController {
    func closeToStyleTab() {
        let tabBarController = view.window?.rootViewController?.findTabBarController()
        tabBarController?.selectedIndex = 0

        dismiss(animated: true) {
            tabBarController?.selectedViewController?.dismiss(animated: false)
            if let nav = tabBarController?.selectedViewController as? UINavigationController {
                nav.popToRootViewController(animated: false)
            }
        }
    }
}

extension UIViewController {
    func findTabBarController() -> UITabBarController? {
        if let tabBarController = self as? UITabBarController {
            return tabBarController
        }

        for child in children {
            if let tabBarController = child.findTabBarController() {
                return tabBarController
            }
        }

        if let presentedViewController,
           let tabBarController = presentedViewController.findTabBarController() {
            return tabBarController
        }

        return nil
    }
}

private extension TryOnViewController {
    func buildPreviewImage() -> UIImage? {
        guard let userTemplateImage else {
            return garmentImage
        }

        let canvasSize = CGSize(width: 900, height: 1200)
        let renderer = UIGraphicsImageRenderer(size: canvasSize)

        return renderer.image { _ in
            UIColor.black.setFill()
            UIRectFill(CGRect(origin: .zero, size: canvasSize))

            let userRect = aspectFillRect(
                for: userTemplateImage.size,
                in: CGRect(origin: .zero, size: canvasSize)
            )
            userTemplateImage.draw(in: userRect)

            UIColor.black.withAlphaComponent(0.08).setFill()
            UIRectFill(CGRect(origin: .zero, size: canvasSize))

            guard let garmentImage else { return }

            let garmentBounds = CGRect(
                x: canvasSize.width * 0.18,
                y: canvasSize.height * 0.16,
                width: canvasSize.width * 0.64,
                height: canvasSize.height * 0.56
            )
            let garmentRect = aspectFitRect(for: garmentImage.size, in: garmentBounds)
            garmentImage.draw(in: garmentRect, blendMode: .normal, alpha: 0.95)
        }
    }

    func aspectFitRect(for imageSize: CGSize, in bounds: CGRect) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return bounds }

        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale

        return CGRect(
            x: bounds.midX - (width / 2),
            y: bounds.midY - (height / 2),
            width: width,
            height: height
        )
    }

    func aspectFillRect(for imageSize: CGSize, in bounds: CGRect) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else { return bounds }

        let scale = max(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let width = imageSize.width * scale
        let height = imageSize.height * scale

        return CGRect(
            x: bounds.midX - (width / 2),
            y: bounds.midY - (height / 2),
            width: width,
            height: height
        )
    }
}
