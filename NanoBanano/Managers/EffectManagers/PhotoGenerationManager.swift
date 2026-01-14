//
//  PhotoGenerationManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI

@MainActor
final class PhotoGenerationManager {
    
    private let apiManager = APIManager.shared
    private let coreDataManager: GenerationCoreDataManager = .shared
    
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
            throw GenerationError.imageResizeFailed
        }
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            throw GenerationError.imageProcessingFailed
        }
        
        let response = try await apiManager.generateImageWithTemplate(templateId: templateId, imageData: imageData)
        let id = response.data.jobId
        
        CommonManager.shared.createPreviewImage(imageData: imageData, id: id)

        let model = coreDataManager.addNewEntity(item: GenerationModel(
            id: id,
            title: templateTitle,
            url: "",
            createType: .photo,
            generatorMode: .templates,
            effectId: templateId,
            prompt: "",
            status: .pending,
            errorText: nil
        ))

        let finalURL = try await waitForGenerationResult(jobId: id)
        
        return GenerationResult(model: model, finalURL: finalURL)
    }
    
    func generateWithPrompt(
        prompt: String,
        id: String
    ) async throws -> String {
        
        let response = try await apiManager.generateImageWithPrompt(prompt: prompt)
        let jobId = response.data.jobId
        let finalURL = try await waitForGenerationResult(jobId: jobId)

        guard let url = URL(string: finalURL) else {
            throw GenerationError.generationFailed("Invalid URL")
        }

        try await downloadAndSaveImage(url: url, id: id)
        
        return finalURL
    }

    func generateWithPromptAndImage(
        prompt: String,
        image: UIImage,
        id: String
    ) async throws -> String {

        let targetSize = CGSize(width: 1024, height: 1024)

        guard let resizedImage = CommonManager.shared.resizeImage(image: image, targetSize: targetSize) else {
            throw GenerationError.imageResizeFailed
        }

        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            throw GenerationError.imageProcessingFailed
        }

        CommonManager.shared.createPreviewImage(imageData: imageData, id: id)

        let response = try await apiManager.generateImageWithTemplateAndPrompt(promptText: prompt, templateId: 0, imageData: imageData)
        let jobId = response.data.jobId
        let finalURL = try await waitForGenerationResult(jobId: jobId)

        guard let url = URL(string: finalURL) else {
            throw GenerationError.generationFailed("Invalid URL")
        }

        try await downloadAndSaveImage(url: url, id: id)
        
        return finalURL
    }
    
    func downloadAndSaveImage(url: URL, id: String) async throws {
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw GenerationError.downloadFailed("HTTP status: \(response)")
        }
        
        guard !data.isEmpty else {
            throw GenerationError.downloadFailed("Empty data")
        }
        
        guard let photoFileURL = CommonManager.shared.createDirectoryAndGetURL(
            for: AppConstants.aiImages,
            fileName: id + ".jpeg"
        ) else {
            throw GenerationError.downloadFailed("Failed to create file path")
        }
        
        try data.write(to: photoFileURL)
        print("✅ Изображение сохранено по пути: \(photoFileURL)")
    }
    
    // MARK: - Private
    
    private func waitForGenerationResult(jobId: String) async throws -> String {
        var resultURL: String? = nil
        
        while resultURL == nil {
            let statusResponse = try await apiManager.fetchImageGenerationStatus(jobId: jobId)

            if statusResponse.error {
                throw GenerationError.generationFailed("Ошибка обработки изображения")
            }

            resultURL = statusResponse.data.resultUrl
            
            if resultURL == nil {
                try await Task.sleep(nanoseconds: 3_000_000_000) // Ждем 3 секунды
            }
        }
        
        guard let finalURL = resultURL else {
            throw GenerationError.generationFailed("API не вернул ссылку на изображение")
        }
        
        return finalURL
    }
}

enum GenerationError: LocalizedError {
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
