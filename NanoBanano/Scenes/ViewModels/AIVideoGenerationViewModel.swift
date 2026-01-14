//
//  AIVideoGenerationViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import AVFoundation
import Combine
internal import Photos

@MainActor
final class AIVideoGenerationViewModel: ObservableObject, ImageSelectionViewModel {

    // MARK: - Category Management
    let videoCategoryManager = VideoCategoryManager()
    let categoryScrollManager = CategoryScrollManager()
    
    // Для обратной совместимости и работы onChange
    @Published var selectedVideoCategory: Int = 0 {
        didSet {
            // Синхронизируем изменения из ViewModel в videoCategoryManager
            // Только если не идет синхронизация из videoCategoryManager
            if !isSyncingFromCategoryManager && videoCategoryManager.selectedCategory != selectedVideoCategory {
                videoCategoryManager.selectCategory(selectedVideoCategory)
            }
        }
    }
    
    @Published var selectedVideoTemplates: [VideoTemplate] = [] {
        didSet {
            // Синхронизируем изменения из ViewModel в videoCategoryManager
            // Только если не идет синхронизация из videoCategoryManager
            if !isSyncingFromCategoryManager {
                // Быстрая проверка: сравниваем только count и первый элемент
                if videoCategoryManager.selectedTemplates.count != selectedVideoTemplates.count ||
                   videoCategoryManager.selectedTemplates.first?.id != selectedVideoTemplates.first?.id {
                    videoCategoryManager.selectedTemplates = selectedVideoTemplates
                }
            }
        }
    }
    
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
    @Published var selectedVideoTemplate: VideoTemplate?
    @Published var selectedVideoTemplateForGenerate: VideoTemplate?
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
    private let videoGenerationManager = VideoGenerationManager()
    private let permissionManager = PermissionManager.shared
    private let coreDataManager = GenerationCoreDataManager.shared
    
    // MARK: - Computed Properties (для обратной совместимости)
    var videoCategories: [VideoCategory] {
        videoCategoryManager.categories
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupCategoryScrollCallbacks()
        setupCategoryManagerObserver()
    }
    
    private func setupCategoryScrollCallbacks() {
        categoryScrollManager.onSwitchToNext = { [weak self] in
            guard let self = self else { return }
            if !self.videoCategoryManager.switchToNext() {
                self.categoryScrollManager.hasSwitchedCategory = false
                self.categoryScrollManager.hasSwitchedCategoryHorizontal = false
                self.categoryScrollManager.hasSwitchedCategoryBottom = false
            }
            // Синхронизация произойдет автоматически через sink
        }
        categoryScrollManager.onSwitchToPrevious = { [weak self] in
            guard let self = self else { return }
            if !self.videoCategoryManager.switchToPrevious() {
                self.categoryScrollManager.hasSwitchedCategoryBack = false
                self.categoryScrollManager.hasSwitchedCategoryBackHorizontal = false
                self.categoryScrollManager.hasSwitchedCategoryBackBottom = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    private func setupCategoryManagerObserver() {
        // Синхронизируем изменения из videoCategoryManager в ViewModel
        videoCategoryManager.$selectedCategory
            .dropFirst() // Пропускаем начальное значение
            .sink { [weak self] newValue in
                guard let self = self, !self.isSyncingFromCategoryManager else { return }
                // Обновляем только если значения отличаются
                if self.selectedVideoCategory != newValue {
                    self.isSyncingFromCategoryManager = true
                    self.selectedVideoCategory = newValue
                    self.isSyncingFromCategoryManager = false
                }
            }
            .store(in: &cancellables)
        
        videoCategoryManager.$selectedTemplates
            .dropFirst() // Пропускаем начальное значение
            .sink { [weak self] newValue in
                guard let self = self, !self.isSyncingFromCategoryManager else { return }
                // Используем сравнение по ссылке для производительности (массивы - value types)
                if self.selectedVideoTemplates.count != newValue.count ||
                   self.selectedVideoTemplates.first?.id != newValue.first?.id {
                    self.isSyncingFromCategoryManager = true
                    self.selectedVideoTemplates = newValue
                    self.isSyncingFromCategoryManager = false
                }
            }
            .store(in: &cancellables)
    }

    func loadVideoTemplates() async {
        await videoCategoryManager.fetchCategories()
        // Синхронизируем после загрузки
        selectedVideoCategory = videoCategoryManager.selectedCategory
        selectedVideoTemplates = videoCategoryManager.selectedTemplates
    }

    // MARK: - Category Switching (для обратной совместимости)
    
    func switchToNextCategory() {
        withAnimation(.easeInOut(duration: 0.3)) {
            if !videoCategoryManager.switchToNext() {
                categoryScrollManager.hasSwitchedCategory = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    func switchToPreviousCategory() {
        withAnimation(.easeInOut(duration: 0.3)) {
            if !videoCategoryManager.switchToPrevious() {
                categoryScrollManager.hasSwitchedCategoryBack = false
            }
            // Синхронизация произойдет автоматически через sink
        }
    }
    
    // Метод для ручного обновления категории извне (например, из UI)
    func selectCategory(_ categoryId: Int) {
        guard !isSyncingFromCategoryManager else { return }
        videoCategoryManager.selectCategory(categoryId)
        // Синхронизация произойдет автоматически через sink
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

}

extension AIVideoGenerationViewModel {
    
    func generationByTemplate() async {
        guard let image = selectedGalleryImage ?? selectedCameraImage else {
            showError("Не выбрано изображение")
            return
        }

        guard let template = selectedVideoTemplateForGenerate else {
            showError("Не выбран шаблон")
            return
        }
        
        showGenerationWaitView = true
        defer {
            showGenerationWaitView = false
            selectedGalleryImage = nil
            selectedCameraImage = nil
        }
        
        do {
            let result = try await videoGenerationManager.generateWithTemplate(
                templateId: template.id,
                image: image,
                templateTitle: template.title
            )
            
            guard let url = URL(string: result.finalURL) else {
                throw VideoGenerationError.downloadFailed("Invalid URL")
            }
            
            try await videoGenerationManager.downloadAndSaveVideo(
                url: url,
                urlString: result.finalURL,
                id: result.model.id
            )

            generatedModel = coreDataManager.savedEntities.first(where: { $0.id == result.model.id })
        } catch {
            print("❌ Ошибка генерации: \(error.localizedDescription)")
            showErrorGeneration = true
        }
    }
    
    private func showError(_ message: String) {
        print(message)
        showErrorGeneration = true
    }
}


