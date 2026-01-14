//
//  VideoCategoryManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI
import Combine

@MainActor
final class VideoCategoryManager: ObservableObject {
    
    @Published var selectedCategory: Int = 0
    @Published var categories: [VideoCategory] = []
    @Published var selectedTemplates: [VideoTemplate] = []
    
    private let apiManager = APIManager.shared
    private var preloadTask: Task<Void, Never>?
    
    func fetchCategories() async {
        do {
            let mapped = try await apiManager.fetchVideoTemplates()
                .filter { !$0.templates.isEmpty }
            
            selectedCategory = mapped.first?.id ?? 0
            categories = mapped
            selectedTemplates = mapped.first?.templates ?? []

            // ✅ отменяем предыдущий прелоад
            preloadTask?.cancel()

            // ✅ запускаем новый (управляемый)
            preloadTask = Task(priority: .utility) { [mapped] in
                await preloadPreviews(mapped)
            }
        } catch {
            print("не удалось загрузить шаблоны видео: \(error)")
        }
    }
    
    nonisolated private func preloadPreviews(_ mapped: [VideoCategory]) async {
        for category in mapped {
            for item in category.templates {
                if Task.isCancelled { return }
                
                guard let url = URL(string: item.preview), !item.preview.isEmpty else { continue }
                if (await MediaCacheManager.shared.fetchMedia(from: url)) != nil {
                    _ = await MediaCacheManager.shared.videoPreview(from: url)
                }
            }
        }
    }

    func selectCategory(_ categoryId: Int) {
        if let category = categories.first(where: { $0.id == categoryId }) {
            selectedCategory = categoryId
            selectedTemplates = category.templates
        }
    }
    
    func switchToNext() -> Bool {
        guard !categories.isEmpty else { return false }
        guard let currentIndex = categories.firstIndex(where: { $0.id == selectedCategory }) else {
            return false
        }
        // Цикличность: если на последней категории, переключаемся на первую
        let nextIndex = currentIndex < categories.count - 1 ? currentIndex + 1 : 0
        let nextCategory = categories[nextIndex]
        selectCategory(nextCategory.id)
        return true
    }
    
    func switchToPrevious() -> Bool {
        guard !categories.isEmpty else { return false }
        guard let currentIndex = categories.firstIndex(where: { $0.id == selectedCategory }) else {
            return false
        }
        
        // Цикличность: если на первой категории, переключаемся на последнюю
        let previousIndex = currentIndex > 0 ? currentIndex - 1 : categories.count - 1
        let previousCategory = categories[previousIndex]
        selectCategory(previousCategory.id)
        return true
    }
    
    deinit {
        preloadTask?.cancel()
    }

}
