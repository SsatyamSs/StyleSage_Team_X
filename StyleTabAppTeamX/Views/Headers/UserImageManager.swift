import UIKit

final class UserImageManager {

    static let shared = UserImageManager()

    private let fileName = "user_profile.jpg"

    // 📥 SAVE
    func saveImage(_ image: UIImage) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }

        let url = getFileURL()

        try? data.write(to: url)

        print("✅ Image saved at:", url)
    }

    // 📤 LOAD
    func loadImage() -> UIImage? {
        let url = getFileURL()

        guard let data = try? Data(contentsOf: url) else { return nil }

        return UIImage(data: data)
    }

    func hasSavedImage() -> Bool {
        FileManager.default.fileExists(atPath: getFileURL().path)
    }

    private func getFileURL() -> URL {
        let path = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return path.appendingPathComponent(fileName)
    }
}
