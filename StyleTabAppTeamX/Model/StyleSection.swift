//
//  StyleSection.swift
//  StyleTabAppTeamX
//
//  Created by Shambhavi Gupta on 09/02/26.
//
import UIKit
enum StyleSection: Int, CaseIterable {
    case greeting
    case styleActions
    case planner
    case upcomingEvents
}

struct EventModel {
    let title: String
    let time: String
    let date: String
    let status: EventStatus
    let image: UIImage?  
}
enum EventStatus {
    case ready
    case prepare
}
