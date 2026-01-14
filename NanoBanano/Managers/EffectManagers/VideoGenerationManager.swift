//
//  VideoGenerationManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI

@MainActor
final class VideoGenerationManager {
    
    private let apiManager = APIManager.shared
    private let coreDataManager: GenerationCoreDataManager = .shared
    private let appRateViewModel = AppRateViewModel.shared
    
    struct GenerationResult {
        let model: GenerationModel
        let finalURL: String
    }
    
    func generateWithTemplate(
        templateId: Int,
        image: UIImage,
        templateTitle: String
    ) async throws -> GenerationResult {
        
        let targetSize = CGSize(width: 1024, height: 1024)
        
        guard let resizedImage = CommonManager.shared.resizeImage(image: image, targetSize: targetSize) else {
            throw VideoGenerationError.imageResizeFailed
        }
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            throw VideoGenerationError.imageProcessingFailed
        }
        
        let response = try await apiManager.generationByTemplate(templateId: templateId, imageData: imageData)
        
        guard let id = response.data?.generationId else {
            throw VideoGenerationError.generationFailed("no generation id")
        }
        
        CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
        
        let model = coreDataManager.addNewEntity(item: GenerationModel(
            id: id,
            title: templateTitle,
            url: "",
            createType: .video,
            generatorMode: .templates,
            effectId: templateId,
            prompt: "",
            status: .pending,
            errorText: nil
        ))
        
        let finalURL = try await waitForGenerationToFinish(generationId: id)
        
        return GenerationResult(model: model, finalURL: finalURL)
    }

    func generateFromImageAndPrompt(
        image: UIImage,
        prompt: String,
        quality: Quality,
        id: String
    ) async throws -> String {
        
        
        // подготовка превью
        let targetSize = CGSize(width: 1024, height: 1024)
        
        guard let resizedImage = CommonManager.shared.resizeImage(image: image, targetSize: targetSize) else {
            throw VideoGenerationError.imageResizeFailed
        }
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            throw VideoGenerationError.imageProcessingFailed
        }
        
        // сохраняем превью
        CommonManager.shared.createPreviewImage(imageData: imageData, id: id)

        // получаем ответ
        let response = try await apiManager.generateFromImageAndPrompt(imageData: imageData, promptText: prompt, quality: quality)

        // проверяем id
        
        guard let generationId = response.data?.generationId else {
            throw VideoGenerationError.generationFailed("no generation id")
        }
        
        // ждем результат генерации
        let finalURL = try await waitForGenerationToFinish(generationId: generationId)
        
        
        guard let url = URL(string: finalURL) else {
            throw VideoGenerationError.downloadFailed("Invalid URL")
        }
        // сохраняем результат
        try await downloadAndSaveVideo(
            url: url,
            urlString: finalURL,
            id: id
        )

        return finalURL
    }
    
    func generateWithPrompt(
        prompt: String,
        quality: Quality,
        id: String
    ) async throws -> String {
        
        let response = try await apiManager.generateVideoWithPrompt(promptText: prompt, quality: quality)

        guard let generationId = response.data?.generationId else {
            throw VideoGenerationError.generationFailed("no generation id")
        }

        // ждем результат генерации
        let finalURL = try await waitForGenerationToFinish(generationId: generationId)

        guard let url = URL(string: finalURL) else {
            throw VideoGenerationError.downloadFailed("Invalid URL")
        }
        // сохраняем результат
        try await downloadAndSaveVideo(
            url: url,
            urlString: finalURL,
            id: id
        )

        return finalURL
    }
    
    func downloadAndSaveVideo(url: URL, urlString: String, id: String) async throws {
        guard let fileURL = CommonManager.shared.createDirectoryAndGetURL(
            for: AppConstants.aiVideos,
            fileName: id + ".mov"
        ) else {
            throw VideoGenerationError.downloadFailed("Failed to create file path")
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        try data.write(to: fileURL)
        print("Видео сохранено по пути: \(fileURL)")

        coreDataManager.update(id: id, url: urlString)
        NavigationManager.shared.showResultView = true
        appRateViewModel.incrementVideoGeneration()
        appRateViewModel.shouldShowRateAlert()
    }
    
    // MARK: - Private
    
    private func waitForGenerationToFinish(generationId: String) async throws -> String {
        for _ in 0..<50 {
            let statusResponse: VideoResponseStatus = try await apiManager.fetchStatusAIVideo(generationId: generationId)
            
            if statusResponse.data.status == "finished" {
                guard let resultUrl = statusResponse.data.resultUrl else {
                    throw VideoGenerationError.generationFailed("Не удалось получить ссылку на видео")
                }
                return resultUrl
            }
            
            print("Ожидание завершения... Прогресс: \(statusResponse.data.progress ?? 0)%")
            try await Task.sleep(nanoseconds: 15_000_000_000) // 15 секунд
        }
        
        throw VideoGenerationError.generationFailed("Время ожидания истекло")
    }
}

enum VideoGenerationError: LocalizedError {
    case imageResizeFailed
    case imageProcessingFailed
    case generationFailed(String)
    case downloadFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .imageResizeFailed:
            return "Не удалось уменьшить размер изображения"
        case .imageProcessingFailed:
            return "Ошибка при обработке изображения"
        case .generationFailed(let message):
            return message
        case .downloadFailed(let message):
            return "Ошибка загрузки: \(message)"
        }
    }
}
