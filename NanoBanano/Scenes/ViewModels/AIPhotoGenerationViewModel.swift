//
//  AIPhotoGenerationViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import AVFoundation
internal import Photos
import Combine

@MainActor
final class AIPhotoGenerationViewModel: ObservableObject, ImageSelectionViewModel {

    // MARK: - Category Management
    let categoryManager = PhotoCategoryManager()
    let categoryScrollManager = CategoryScrollManager()
    
    // Для обратной совместимости и работы onChange
    @Published var selectedImageCategory: Int = 0 {
        didSet {
            // Синхронизируем изменения из ViewModel в categoryManager
            // Только если не идет синхронизация из categoryManager
            if !isSyncingFromCategoryManager && categoryManager.selectedCategory != selectedImageCategory {
                categoryManager.selectCategory(selectedImageCategory)
            }
        }
    }

    @Published var selectedImageTemplates: [ImageTemplateEffect] = [] {
        didSet {
            // Синхронизируем изменения из ViewModel в categoryManager
            // Только если не идет синхронизация из categoryManager
            if !isSyncingFromCategoryManager {
                // Быстрая проверка: сравниваем только count и первый элемент
                if categoryManager.selectedTemplates.count != selectedImageTemplates.count ||
                   categoryManager.selectedTemplates.first?.id != selectedImageTemplates.first?.id {
                    categoryManager.selectedTemplates = selectedImageTemplates
                }
            }
        }
    }
    
    @Published var allTemplates: [ImageTemplateEffect] = []

    // Флаг для предотвращения циклических обновлений
    private var isSyncingFromCategoryManager = false

    // MARK: - Image Selection
    @Published var selectedGalleryImage: UIImage?
    @Published var selectedCameraImage: UIImage?
    @Published var selectedGalleryImageForPrompt: UIImage?
    @Published var selectedCameraImageForPrompt: UIImage?
    
    @Published var activeImagePicker: ImagePickerTarget?
    @Published var activeCameraTarget: CameraTarget?
    
    // MARK: - Template Selection
    @Published var selectedGeneratorMode: GeneratorMode = .templates
    @Published var selectedImageTemplate: ImageTemplateEffect?
    @Published var selectedImageTemplateForGenerate: ImageTemplateEffect?
    @Published var generatedModel: GenerationModel?
    
    // MARK: - UI State
    @Published var showCamera: Bool = false
    @Published var isImagePickerPresented: Bool = false
    @Published var showCameraAccessAlert: Bool = false
    @Published var showPhotoAccessAlert: Bool = false
    @Published var showErrorGeneration: Bool = false
    @Published var showGenerationWaitView: Bool = false
    @Published var showConfirmation: Bool = false
    @Published var copied: Bool = false
    
    // MARK: - Prompt
    @Published var isPromptPresented: Bool = false
    @Published var promptOffset: CGFloat = UIScreen.screenHeight
    @Published var prompt: String = ""
    
    // MARK: - Managers
    private let generationManager = PhotoGenerationManager()
    private let permissionManager = PermissionManager.shared
    private let coreDataManager: GenerationCoreDataManager = .shared

    // MARK: - Computed Properties (для обратной совместимости)
    var imageTemplateCategories: [ImageTemplateCategory] {
        categoryManager.categories
    }
    
    var temlplateDictionary: [Int: [ImageTemplateEffect]] {
        categoryManager.templateDictionary
    }
    
    init() {
        setupCategoryScrollCallbacks()
        setupCategoryManagerObserver()
    }
    
    private func setupCategoryScrollCallbacks() {

        categoryScrollManager.onSwitchToNext = { [weak self] in
            guard let self = self else { return }
            if !self.categoryManager.switchToNext() {
                self.categoryScrollManager.hasSwitchedCategory = false
                self.categoryScrollManager.hasSwitchedCategoryHorizontal = false
                self.categoryScrollManager.hasSwitchedCategoryBottom = false
            }
            // Синхронизация произойдет автоматически через sink
        }

        categoryScrollManager.onSwitchToPrevious = { [weak self] in
            guard let self = self else { return }
            if !self.categoryManager.switchToPrevious() {
                self.categoryScrollManager.hasSwitchedCategoryBack = false
                self.categoryScrollManager.hasSwitchedCategoryBackHorizontal = false
                self.categoryScrollManager.hasSwitchedCategoryBackBottom = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    private func setupCategoryManagerObserver() {
        // Синхронизируем изменения из categoryManager в ViewModel
        categoryManager.$selectedCategory
            .dropFirst() // Пропускаем начальное значение
            .sink { [weak self] newValue in
                guard let self = self, !self.isSyncingFromCategoryManager else { return }
                // Обновляем только если значения отличаются
                if self.selectedImageCategory != newValue {
                    self.isSyncingFromCategoryManager = true
                    self.selectedImageCategory = newValue
                    self.isSyncingFromCategoryManager = false
                }
            }
            .store(in: &cancellables)

        categoryManager.$selectedTemplates
            .dropFirst() // Пропускаем начальное значение
            .sink { [weak self] newValue in
                guard let self = self, !self.isSyncingFromCategoryManager else { return }
                // Используем сравнение по ссылке для производительности (массивы - value types)
                if self.selectedImageTemplates.count != newValue.count ||
                   self.selectedImageTemplates.first?.id != newValue.first?.id {
                    self.isSyncingFromCategoryManager = true
                    self.selectedImageTemplates = newValue
                    self.isSyncingFromCategoryManager = false
                }
            }
            .store(in: &cancellables)

        categoryManager.$categories
            .sink { [weak self] newValue in
                guard let self = self else { return }
                self.allTemplates = newValue.flatMap({ $0.effects })
            }
            .store(in: &cancellables)
        
    }
    
    private var cancellables = Set<AnyCancellable>()

    func fetchImageTemplates() async {
        await categoryManager.fetchCategories()
        // Синхронизируем после загрузки
        selectedImageCategory = categoryManager.selectedCategory
        selectedImageTemplates = categoryManager.selectedTemplates
    }
    
    func generationByTemplate() async {
        guard let image = selectedGalleryImage ?? selectedCameraImage else {
            showError("Не выбрано изображение")
            return
        }

        guard let template = selectedImageTemplateForGenerate else {
            showError("Не выбран шаблон")
            return
        }

        showGenerationWaitView = true
        defer { showGenerationWaitView = false }

        do {
            let result = try await generationManager.generateWithTemplate(
                templateId: template.id,
                image: image,
                templateTitle: template.title
            )
            
            guard let url = URL(string: result.finalURL) else {
                throw GenerationError.downloadFailed("Invalid URL")
            }
            
            try await generationManager.downloadAndSaveImage(url: url, id: result.model.id)

            coreDataManager.update(id: result.model.id, url: result.finalURL)
            NavigationManager.shared.showResultView = true
            generatedModel = coreDataManager.savedEntities.first(where: { $0.id == result.model.id })

        } catch {
            print("❌ Ошибка генерации: \(error.localizedDescription)")
            showErrorGeneration = true
        }
    }
    
    private func showError(_ message: String) {
        showErrorGeneration = true
        print(message)
    }
    
    @MainActor
    func choosePhotoLibrary(type: ImagePickerTarget) {
        if permissionManager.photoPermissionGranted {
            activeImagePicker = type
        } else {
            if permissionManager.photoLibraryPermissionStatus == .notDetermined {
                permissionManager.requestPhotoLibraryPermission()
            } else {
                showPhotoAccessAlert = true
            }
        }
    }
    
    @MainActor
    func takePhoto(type: CameraTarget) {
        if permissionManager.cameraPermissionGranted {
            activeCameraTarget = type
        } else {
            if permissionManager.cameraPermissionStatus == .notDetermined {
                permissionManager.requestCameraPermission()
            } else {
                showCameraAccessAlert = true
            }
        }
    }
    
    // MARK: - Category Switching (для обратной совместимости)
    
    func switchToNextCategory() {
        withAnimation(.easeInOut(duration: 0.3)) {
            if !categoryManager.switchToNext() {
                categoryScrollManager.hasSwitchedCategory = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    func switchToPreviousCategory() {
        withAnimation(.easeInOut(duration: 0.3)) {
            if !categoryManager.switchToPrevious() {
                categoryScrollManager.hasSwitchedCategoryBack = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    // Метод для ручного обновления категории извне (например, из UI)
    func selectCategory(_ categoryId: Int) {
        guard !isSyncingFromCategoryManager else { return }
        categoryManager.selectCategory(categoryId)
        // Синхронизация произойдет автоматически через sink
    }
    
}


