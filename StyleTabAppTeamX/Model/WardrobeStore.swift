import Foundation
import CoreData
import UIKit

class WardrobeStore {

    private let sampleWardrobeSeededKey = "WardrobeStore.sampleWardrobeSeeded"

    private var appContext: NSManagedObjectContext {
        let app = UIApplication.shared.delegate as! AppDelegate
        return app.context
    }

    // MARK: - Singleton
    static let shared = WardrobeStore()

    private init() {
        copySeedJSONIfNeeded()
        loadFromDisk()
    }

    // MARK: - File URL
    private var fileURL: URL {
        let doc = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return doc.appendingPathComponent("wardrobe.json")
    }

    // MARK: - Data
    var wardrobeItems: [ClothingItem] = []
    var recentlyDeleted: [ClothingItem] = []

    // MARK: - COPY SEED JSON
    private func copySeedJSONIfNeeded() {
        let fm = FileManager.default
        guard let bundleURL = Bundle.main.url(forResource: "wardrobe", withExtension: "json") else {
            print("❌ Seed JSON not found in bundle"); return
        }

        var shouldCopy = !fm.fileExists(atPath: fileURL.path)

        if !shouldCopy, let data = try? Data(contentsOf: fileURL),
           let decoder = try? { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }(),
           let items = try? decoder.decode([ClothingItem].self, from: data) {
            // ✅ changed isDeleted → itemIsDeleted
            let visible = items.filter { !($0.itemIsDeleted && $0.status == "Available") }.count
            if visible == 0 { shouldCopy = true; print("⚠️ Existing JSON empty — reseeding") }
        }

        if shouldCopy {
            try? fm.removeItem(at: fileURL)
            try? fm.copyItem(at: bundleURL, to: fileURL)
            print("✅ Seed JSON copied")
        }
    }

    // MARK: - LOAD
    func loadFromDisk() {
        let context = appContext
        let request = NSFetchRequest<NSManagedObject>(entityName: "ClothingItem")
        do {
            let all = try context.fetch(request)
            if all.isEmpty && !UserDefaults.standard.bool(forKey: sampleWardrobeSeededKey) {
                seedSampleWardrobe()
                UserDefaults.standard.set(true, forKey: sampleWardrobeSeededKey)
                loadFromDisk()
                return
            }
            // ✅ changed "isDeleted" → "itemIsDeleted"
            // ✅ CORRECT
            recentlyDeleted = all
                .filter { ($0.value(forKey: "itemIsDeleted") as? Bool) == true }
                .map { ClothingItem(fromCoreData: $0) }

            wardrobeItems = all
                .filter { !(($0.value(forKey: "itemIsDeleted") as? Bool) == true) }
                .map { ClothingItem(fromCoreData: $0) }
            print("Loaded \(wardrobeItems.count) items from CoreData")
        } catch {
            print("CoreData load failed: \(error)")
        }
    }

    private func seedSampleWardrobe() {
        wardrobeItems = sampleWardrobeItems()
        recentlyDeleted = []
        saveToDisk()
        print("✅ Sample wardrobe seeded")
    }

    private func sampleWardrobeItems() -> [ClothingItem] {
        let baseDate = Date()

        return [
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E001") ?? UUID(),
                name: "Weekend Denim Outfit",
                category: .outfit,
                subCategory: "Casual Set",
                imageName: "outfit_1",
                brand: "StyleTab",
                color: "blue",
                season: .spring,
                occasion: "Casual",
                price: 89,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Denim",
                size: "M"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E002") ?? UUID(),
                name: "Soft Neutral Outfit",
                category: .outfit,
                subCategory: "Everyday Set",
                imageName: "outfit_2",
                brand: "StyleTab",
                color: "white",
                season: .summer,
                occasion: "Work",
                price: 76,
                timesWorn: 1,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Cotton",
                size: "M"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E003") ?? UUID(),
                name: "Daily Layered Outfit",
                category: .outfit,
                subCategory: "Layered Set",
                imageName: "demo_outfit",
                brand: "StyleTab",
                color: "black",
                season: .autumn,
                occasion: "Casual",
                price: 68,
                timesWorn: 0,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Cotton",
                size: "M"
            ),

            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E101") ?? UUID(),
                name: "Classic White Tee",
                category: .upper,
                subCategory: "T-Shirts",
                imageName: "upper_1",
                brand: "Uniqlo",
                color: "white",
                season: .summer,
                occasion: "Casual",
                price: 29,
                timesWorn: 4,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Cotton",
                size: "M"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E102") ?? UUID(),
                name: "Blue Button Shirt",
                category: .upper,
                subCategory: "Shirts",
                imageName: "upper_2",
                brand: "Gap",
                color: "blue",
                season: .spring,
                occasion: "Work",
                price: 49,
                timesWorn: 3,
                addedAt: baseDate,
                fit: "Slim Fit",
                fabric: "Cotton",
                size: "M"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E103") ?? UUID(),
                name: "Yellow Summer Top",
                category: .upper,
                subCategory: "Blouses",
                imageName: "yellow_top",
                brand: "Zara",
                color: "yellow",
                season: .summer,
                occasion: "Casual",
                price: 39,
                timesWorn: 1,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Linen",
                size: "S"
            ),

            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E201") ?? UUID(),
                name: "Blue Denim Jeans",
                category: .bottoms,
                subCategory: "Jeans",
                imageName: "blue_jeans",
                brand: "Levi's",
                color: "blue",
                season: .spring,
                occasion: "Casual",
                price: 69,
                timesWorn: 5,
                addedAt: baseDate,
                fit: "Slim Fit",
                fabric: "Denim",
                size: "32"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E202") ?? UUID(),
                name: "Black Tailored Pants",
                category: .bottoms,
                subCategory: "Pants",
                imageName: "bottom_1",
                brand: "H&M",
                color: "black",
                season: .autumn,
                occasion: "Work",
                price: 45,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Polyester",
                size: "32"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E203") ?? UUID(),
                name: "Light Casual Shorts",
                category: .bottoms,
                subCategory: "Shorts",
                imageName: "bottom_2",
                brand: "Gap",
                color: "beige",
                season: .summer,
                occasion: "Beach",
                price: 32,
                timesWorn: 1,
                addedAt: baseDate,
                fit: "Relaxed",
                fabric: "Cotton",
                size: "M"
            ),

            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E301") ?? UUID(),
                name: "Floral Day Dress",
                category: .dresses,
                subCategory: "Casual",
                imageName: "floarl_dreaa",
                brand: "Zara",
                color: "pink",
                season: .spring,
                occasion: "Casual",
                price: 59,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Cotton",
                size: "S"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E302") ?? UUID(),
                name: "Casual Midi Dress",
                category: .dresses,
                subCategory: "Casual",
                imageName: "casual_dress",
                brand: "H&M",
                color: "blue",
                season: .summer,
                occasion: "Casual",
                price: 54,
                timesWorn: 1,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Linen",
                size: "M"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E303") ?? UUID(),
                name: "Party Evening Dress",
                category: .dresses,
                subCategory: "Party",
                imageName: "party_dress",
                brand: "Mango",
                color: "red",
                season: .winter,
                occasion: "Party",
                price: 79,
                timesWorn: 0,
                addedAt: baseDate,
                fit: "Slim Fit",
                fabric: "Silk",
                size: "S"
            ),

            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E401") ?? UUID(),
                name: "Navy Running Sneakers",
                category: .shoes,
                subCategory: "Sneakers",
                imageName: "sneker",
                brand: "Nike",
                color: "blue",
                season: .spring,
                occasion: "Sport",
                price: 95,
                timesWorn: 4,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Synthetic",
                size: "8"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E402") ?? UUID(),
                name: "Black Leather Boots",
                category: .shoes,
                subCategory: "Boots",
                imageName: "boot",
                brand: "Prada",
                color: "black",
                season: .winter,
                occasion: "Casual",
                price: 120,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Leather",
                size: "8"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E403") ?? UUID(),
                name: "Evening Heels",
                category: .shoes,
                subCategory: "Heels",
                imageName: "heel",
                brand: "Aldo",
                color: "brown",
                season: .autumn,
                occasion: "Formal",
                price: 72,
                timesWorn: 1,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Leather",
                size: "8"
            ),

            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E501") ?? UUID(),
                name: "Tan Handbag",
                category: .accessories,
                subCategory: "Bags",
                imageName: "hand_bag",
                brand: "H&M",
                color: "brown",
                season: .spring,
                occasion: "Work",
                price: 64,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Leather",
                size: "One Size"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E502") ?? UUID(),
                name: "Classic Sunglasses",
                category: .accessories,
                subCategory: "Sunglasses",
                imageName: "sung",
                brand: "Ray-Ban",
                color: "black",
                season: .summer,
                occasion: "Beach",
                price: 99,
                timesWorn: 3,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Synthetic",
                size: "One Size"
            ),
            ClothingItem(
                id: UUID(uuidString: "3A6B448D-210C-4F0C-8BA3-9B268E49E503") ?? UUID(),
                name: "Everyday Watch",
                category: .accessories,
                subCategory: "Watches",
                imageName: "watch",
                brand: "Fossil",
                color: "gray",
                season: .autumn,
                occasion: "Work",
                price: 145,
                timesWorn: 2,
                addedAt: baseDate,
                fit: "Regular",
                fabric: "Metal",
                size: "One Size"
            )
        ]
    }

    private func syncSeedImageNames(in items: inout [ClothingItem]) -> Bool {
        guard let bundleURL = Bundle.main.url(forResource: "wardrobe", withExtension: "json"),
              let data = try? Data(contentsOf: bundleURL) else { return false }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard let seedItems = try? decoder.decode([ClothingItem].self, from: data) else { return false }

        let seedImageNames = Dictionary(uniqueKeysWithValues: seedItems.map { ($0.id, $0.imageName) })
        var changed = false

        for index in items.indices {
            guard let seedImageName = seedImageNames[items[index].id],
                  items[index].imageName != seedImageName else { continue }
            items[index].imageName = seedImageName
            changed = true
        }

        return changed
    }

    // MARK: - SAVE
    func saveToDisk() {
        let allItems = wardrobeItems + recentlyDeleted
        allItems.forEach { saveSingleItem($0) }
    }

    private func saveSingleItem(_ item: ClothingItem) {
        let context = appContext
        let request = NSFetchRequest<NSManagedObject>(entityName: "ClothingItem")
        request.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)
        let existing = try? context.fetch(request)
        let cdItem   = existing?.first ?? NSEntityDescription.insertNewObject(
            forEntityName: "ClothingItem", into: context)
        cdItem.setValue(item.id,                 forKey: "id")
        cdItem.setValue(item.name,               forKey: "name")
        cdItem.setValue(item.category.rawValue,  forKey: "category")
        cdItem.setValue(item.subCategory,        forKey: "subCategory")
        cdItem.setValue(item.brand,              forKey: "brand")
        cdItem.setValue(item.color,              forKey: "color")
        cdItem.setValue(item.season.rawValue,    forKey: "season")
        cdItem.setValue(item.occasion,           forKey: "occasion")
        cdItem.setValue(item.price,              forKey: "price")
        cdItem.setValue(item.timesWorn,          forKey: "timesWorn")
        cdItem.setValue(item.addedAt,            forKey: "addedAt")
        cdItem.setValue(item.fit,                forKey: "fit")
        cdItem.setValue(item.fabric,             forKey: "fabric")
        cdItem.setValue(item.size,               forKey: "size")
        cdItem.setValue(item.isFavourite,        forKey: "isFavourite")
        // ✅ changed "isDeleted" → "itemIsDeleted"
        cdItem.setValue(item.itemIsDeleted,      forKey: "itemIsDeleted")
        cdItem.setValue(item.lastWornAt,         forKey: "lastWornAt")
        cdItem.setValue(item.status,             forKey: "status")
        cdItem.setValue(item.condition,          forKey: "condition")
        cdItem.setValue(item.imageName,          forKey: "imageURL")
        try? context.save()
    }

    // MARK: - ADD ITEM
    func addItem(_ item: ClothingItem) {
        wardrobeItems.append(item)
        saveToDisk()
    }

    // MARK: - GET
    func getAllItems() -> [ClothingItem] {
        return wardrobeItems
    }

    func items(for category: CategoryType) -> [ClothingItem] {
        return wardrobeItems.filter { $0.category == category }
    }

    func getItem(by id: UUID) -> ClothingItem? {
        return wardrobeItems.first(where: { $0.id == id })
    }

    // MARK: - FAVOURITES
    func getFavouriteItems() -> [ClothingItem] {
        // ✅ changed isDeleted → itemIsDeleted
        return wardrobeItems.filter { $0.isFavourite && !$0.itemIsDeleted }
    }

    func toggleFavourite(id: UUID) {
        guard let index = wardrobeItems.firstIndex(where: { $0.id == id }) else { return }
        wardrobeItems[index].isFavourite.toggle()
        saveToDisk()
        NotificationCenter.default.post(
            name: NSNotification.Name("FavouriteUpdated"),
            object: nil
        )
    }

    // MARK: - DELETE
    func deleteItem(id: UUID) {
        if let index = wardrobeItems.firstIndex(where: { $0.id == id }) {
            var item = wardrobeItems.remove(at: index)
            // ✅ changed isDeleted → itemIsDeleted
            item.itemIsDeleted = true
            item.status        = "Available"
            recentlyDeleted.append(item)
            saveToDisk()
        }
    }

    // MARK: - RESTORE
    func restoreItem(id: UUID) {
        if let index = recentlyDeleted.firstIndex(where: { $0.id == id }) {
            var item = recentlyDeleted.remove(at: index)
            // ✅ changed isDeleted → itemIsDeleted
            item.itemIsDeleted = false
            wardrobeItems.append(item)
            saveToDisk()
        }
    }

    // MARK: - STATS
    func totalItems() -> Int {
        return wardrobeItems.count
    }

    func totalValue() -> Double {
        return wardrobeItems.reduce(0) { $0 + $1.price }
    }

    // MARK: - INSIGHTS
    func topColor(in category: CategoryType) -> String {
        let items = items(for: category)
        let counts = Dictionary(grouping: items, by: { $0.color }).mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key ?? "-"
    }

    func leastPicked(in category: CategoryType) -> String {
        let items = items(for: category)
        return items.min(by: { $0.timesWorn < $1.timesWorn })?.name ?? "-"
    }

    func topBrand(in category: CategoryType) -> String {
        let items = items(for: category)
        let counts = Dictionary(grouping: items, by: { $0.brand }).mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key ?? "-"
    }

    func availableFits(in category: CategoryType) -> String {
        let items = items(for: category)
        let available = items.filter { $0.status == "Available" }.count
        return "\(available)/\(items.count)"
    }
}
