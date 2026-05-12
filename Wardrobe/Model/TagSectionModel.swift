//
//  TagSectionModel.swift
//  end
//
//  Created by geu on 20/02/26.
//
struct TageSectionModel {

    var title: String

    var defaultItems: [String]
    var aiItems: [String]
    var userItems: [String]

    var selectedItems: [String] = []

    var allItems: [String] {
        return defaultItems + aiItems + userItems
    }
}
