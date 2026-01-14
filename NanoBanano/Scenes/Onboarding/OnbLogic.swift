//
//  OnbLogic.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct PageItem: Equatable {
    let title: String
    let subTitles: String
    let imageName: String
}

struct OnbLogic {
    
    let pageItems: [PageItem]
    
    private(set) var currentPage = 0
    private(set) var currentItem: PageItem
    private(set) var isLastPageItem = false
    
    init() {
        pageItems = OnbLogic.getPageItems()
        currentItem = pageItems.first!
    }
    
    private static func getPageItems() -> [PageItem] {
        let firstItem = PageItem(
            title: "Take photos and\nvideos in chat",
            subTitles: "",
            imageName: "onboardingImage-1"
        )
        let secondItem = PageItem(
            title: "All generations in one\nplace",
            subTitles: "",
            imageName: "onboardingImage-2"
        )
        let thirdItem = PageItem(
            title: "More styles for you",
            subTitles: "",
            imageName: "onboardingImage-3"
        )
        let fourthItem = PageItem(
            title: "Rate our app in the\nApp Store",
            subTitles: "",
            imageName: "onboardingImage-4"
        )
        let fifthItem = PageItem(
            title: "Don't miss new trends",
            subTitles: "Allow notifications",
            imageName: "onboardingImage-5"
        )
        return [firstItem, secondItem, thirdItem, fourthItem, fifthItem]
    }
    
    mutating func switchToNextPageItem() {
        currentPage += 1
        currentItem = pageItems[currentPage]
        if currentPage == pageItems.count - 1 {
            isLastPageItem = true
        }
    }
    
    mutating func switchToLastPage() {
        currentPage = pageItems.count - 1
        currentItem = pageItems[currentPage]
        isLastPageItem = true
    }
}


