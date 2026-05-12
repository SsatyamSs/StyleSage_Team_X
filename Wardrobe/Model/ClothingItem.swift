//
//  ClothingItem.swift
//
import Foundation
import UIKit
import CoreData

enum CategoryType: String, Codable, Sendable {
    case upper       = "upper"
    case bottoms     = "bottoms"
    case dresses     = "dresses"
    case outerwear   = "outerwear"
    case shoes       = "shoes"
    case accessories = "accessories"
    case outfit      = "outfit"
}

enum Season: String, Codable {
    case summer = "summer"
    case winter = "winter"
    case autumn = "autumn"
    case spring = "spring"
    case allSeason = "all season"
}

struct ClothingItem: Codable {
    var id: UUID
    var name: String
    var category: CategoryType
    var subCategory: String
    var imageName: String
    var brand: String
    var color: String
    var season: Season
    var occasion: String
    var price: Double
    var timesWorn: Int
    var addedAt: Date
    var fit: String
    var fabric: String
    var size: String

    var isFavourite: Bool  = false
    var itemIsDeleted: Bool = false   // ✅ renamed from isDeleted
    var lastWornAt: Date?  = nil
    var status: String     = "Available"
    var condition: String  = "New"

    // MARK: - CodingKeys
    enum CodingKeys: String, CodingKey {
        case id, name, category, subCategory, imageName, brand, color, season
        case occasion, price, timesWorn, addedAt, fit, fabric, size
        case isFavourite
        case itemIsDeleted = "isDeleted"  // ✅ maps JSON "isDeleted" → itemIsDeleted
        case lastWornAt, status, condition
    }

    // MARK: - Custom decode (for JSON / Codable)
    init(from decoder: Decoder) throws {
        let c        = try decoder.container(keyedBy: CodingKeys.self)
        id           = try c.decode(UUID.self,         forKey: .id)
        name         = try c.decode(String.self,       forKey: .name)
        category     = try c.decode(CategoryType.self, forKey: .category)
        subCategory  = try c.decode(String.self,       forKey: .subCategory)
        imageName    = try c.decode(String.self,       forKey: .imageName)
        brand        = try c.decode(String.self,       forKey: .brand)
        color        = try c.decode(String.self,       forKey: .color)
        season       = try c.decode(Season.self,       forKey: .season)
        occasion     = try c.decode(String.self,       forKey: .occasion)
        price        = try c.decode(Double.self,       forKey: .price)
        timesWorn    = try c.decode(Int.self,          forKey: .timesWorn)
        addedAt      = try c.decode(Date.self,         forKey: .addedAt)
        fit          = try c.decode(String.self,       forKey: .fit)
        fabric       = try c.decode(String.self,       forKey: .fabric)
        size         = try c.decode(String.self,       forKey: .size)
        isFavourite  = try c.decodeIfPresent(Bool.self,   forKey: .isFavourite)  ?? false
        itemIsDeleted = try c.decodeIfPresent(Bool.self,  forKey: .itemIsDeleted) ?? false
        lastWornAt   = try c.decodeIfPresent(Date.self,   forKey: .lastWornAt)
        status       = try c.decodeIfPresent(String.self, forKey: .status)
                       ?? (itemIsDeleted ? "Lent Out" : "Available")
        condition    = try c.decodeIfPresent(String.self, forKey: .condition) ?? "New"
    }

    // MARK: - Memberwise init
    init(id: UUID, name: String, category: CategoryType, subCategory: String,
         imageName: String, brand: String, color: String, season: Season,
         occasion: String, price: Double, timesWorn: Int, addedAt: Date,
         fit: String, fabric: String, size: String,
         isFavourite: Bool = false, itemIsDeleted: Bool = false,
         lastWornAt: Date? = nil, status: String = "Available",
         condition: String = "New") {
        self.id           = id
        self.name         = name
        self.category     = category
        self.subCategory  = subCategory
        self.imageName    = imageName
        self.brand        = brand
        self.color        = color
        self.season       = season
        self.occasion     = occasion
        self.price        = price
        self.timesWorn    = timesWorn
        self.addedAt      = addedAt
        self.fit          = fit
        self.fabric       = fabric
        self.size         = size
        self.isFavourite  = isFavourite
        self.itemIsDeleted = itemIsDeleted
        self.lastWornAt   = lastWornAt
        self.status       = status
        self.condition    = condition
    }

    // MARK: - CoreData init
    init(fromCoreData object: NSManagedObject) {
        self.id           = object.value(forKey: "id")           as? UUID   ?? UUID()
        self.name         = object.value(forKey: "name")         as? String ?? ""
        let catRaw        = object.value(forKey: "category")     as? String ?? "upper"
        self.category     = CategoryType(rawValue: catRaw)                   ?? .upper
        self.subCategory  = object.value(forKey: "subCategory")  as? String ?? ""
        self.imageName    = object.value(forKey: "imageURL")     as? String ?? ""
        self.brand        = object.value(forKey: "brand")        as? String ?? ""
        self.color        = object.value(forKey: "color")        as? String ?? ""
        let seasonRaw     = object.value(forKey: "season")       as? String ?? "summer"
        self.season       = Season(rawValue: seasonRaw)                      ?? .summer
        self.occasion     = object.value(forKey: "occasion")     as? String ?? ""
        self.price        = object.value(forKey: "price")        as? Double ?? 0
        self.timesWorn    = object.value(forKey: "timesWorn")    as? Int    ?? 0
        self.addedAt      = object.value(forKey: "addedAt")      as? Date   ?? Date()
        self.fit          = object.value(forKey: "fit")          as? String ?? ""
        self.fabric       = object.value(forKey: "fabric")       as? String ?? ""
        self.size         = object.value(forKey: "size")         as? String ?? ""
        self.isFavourite  = object.value(forKey: "isFavourite")  as? Bool   ?? false
        self.itemIsDeleted = object.value(forKey: "itemIsDeleted") as? Bool  ?? false
        self.lastWornAt   = object.value(forKey: "lastWornAt")   as? Date
        self.status       = object.value(forKey: "status")       as? String ?? "Available"
        self.condition    = object.value(forKey: "condition")    as? String ?? "New"
    }
}
