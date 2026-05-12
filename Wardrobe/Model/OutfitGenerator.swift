//
//  OutfitGenerator.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 08/04/26.
//

import Foundation

struct GeneratedOutfit {
    let upper: ClothingItem?
    let bottom: ClothingItem?
    let shoes: ClothingItem?
}

class OutfitGenerator {

    static func generate(from items: [ClothingItem]) -> [GeneratedOutfit] {

        //  Empty wardrobe
        guard !items.isEmpty else { return [] }

        //  Categorize items
        let uppers = items.filter { $0.category == .upper }
        let bottoms = items.filter { $0.category == .bottoms }
        let shoes = items.filter { $0.category == .shoes }

        var results: [GeneratedOutfit] = []

        //  MAIN GENERATION (normal case)
        if !uppers.isEmpty {

            for upper in uppers {

                let bottom = bottoms.randomElement()
                let shoe = shoes.randomElement()

                let outfit = GeneratedOutfit(
                    upper: upper,
                    bottom: bottom,
                    shoes: shoe
                )

                results.append(outfit)
            }
        }

        // 🔥 FALLBACK (no uppers)
        if results.isEmpty {

            for item in items.prefix(3) {

                let outfit = GeneratedOutfit(
                    upper: item,
                    bottom: nil,
                    shoes: nil
                )

                results.append(outfit)
            }
        }

        // 🔥 ENSURE EXACTLY 3 OUTFITS (IMPORTANT)
        if results.isEmpty {
            return []
        }

        var safeResults = results

        var index = 0
        while safeResults.count < 3 {

            let base = safeResults[index % safeResults.count]

            let newOutfit = GeneratedOutfit(
                upper: base.upper,
                bottom: bottoms.isEmpty ? base.bottom : bottoms.randomElement(),
                shoes: shoes.isEmpty ? base.shoes : shoes.randomElement()
            )

            safeResults.append(newOutfit)
            index += 1
        }

        // 🔥 LIMIT TO 3
        return Array(safeResults.prefix(3))
    }
}
