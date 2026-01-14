//
//  PhotoCategoryManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI
import Combine

@MainActor
final class PhotoCategoryManager: ObservableObject {

    @Published var selectedCategory: Int = 0
    @Published var categories: [ImageTemplateCategory] = []
    @Published var selectedTemplates: [ImageTemplateEffect] = []
    @Published var templateDictionary: [Int: [ImageTemplateEffect]] = [:]
    
    private let apiManager = APIManager.shared
    
    func fetchCategories() async {
        do {
            let mapped = try await apiManager.fetchImageTemplates().filter { !$0.effects.isEmpty }
            
            selectedCategory = mapped.first(where: { !$0.effects.isEmpty })?.id ?? 0
            categories = mapped
            selectedTemplates = mapped.first(where: { !$0.effects.isEmpty })?.effects ?? []
            templateDictionary = mapped.reduce(into: [:]) { result, item in
                result[item.id] = item.effects
            }

            print(mapped)

            // Предзагрузка превью в фоне
            Task.detached {
                for category in mapped {
                    for item in category.effects {
                        guard let url = URL(string: item.preview) else { continue }
                        _ = await MediaCacheManager.shared.fetchMedia(from: url)
                        _ = await MediaCacheManager.shared.loadImage(from: url)
                    }
                }
            }
        } catch {
            print("не удалось загрузить шаблоны фото: \(error)")
        }
    }
    
    func selectCategory(_ categoryId: Int) {
        if let category = categories.first(where: { $0.id == categoryId }) {
            selectedCategory = categoryId
            selectedTemplates = category.effects
        }
    }
    
    func switchToNext() -> Bool {
        guard let currentIndex = categories.firstIndex(where: { $0.id == selectedCategory }) else {
            return false
        }
        
        // Циклическое переключение: если на последней категории, переходим к первой
        let nextIndex = (currentIndex + 1) % categories.count
        let nextCategory = categories[nextIndex]
        selectCategory(nextCategory.id)
        return true
    }
    
    func switchToPrevious() -> Bool {
        guard let currentIndex = categories.firstIndex(where: { $0.id == selectedCategory }) else {
            return false
        }
        
        // Циклическое переключение: если на первой категории, переходим к последней
        let previousIndex = (currentIndex - 1 + categories.count) % categories.count
        let previousCategory = categories[previousIndex]
        selectCategory(previousCategory.id)
        return true
    }
}
