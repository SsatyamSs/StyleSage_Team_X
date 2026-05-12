import UIKit

class ImageStorage {
    static func saveImage(_ image: UIImage) -> String? {
        let filename = UUID().uuidString + ".png"
        guard let data = image.pngData() else { return nil }
        let url = getDocumentsDirectory().appendingPathComponent(filename)
        try? data.write(to: url)
        return filename
    }

    static func loadImage(named name: String) -> UIImage? {
        let url = getDocumentsDirectory().appendingPathComponent(name)
        if let img = UIImage(contentsOfFile: url.path) { return img }
        return UIImage(named: name)
    }

    static func loadWardrobeImage(named name: String) -> UIImage? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return loadImage(named: trimmed)
    }

    static func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
