//
//  APIManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Moya
import UIKit

// MARK: - APIManager
class APIManager {
    
    static let shared = APIManager()
    
    let videoGenerationProvider = MoyaProvider<VideoGenerationService>()
    let imageGenerationProvider = MoyaProvider<ImageGenerationService>()
  
    // MARK: -- Video Generation Provider

    func fetchVideoTemplates() async throws -> [VideoCategory] {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.fetchVideoTemplates) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoTemplateResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse.data)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func generationByTemplate(templateId: Int, imageData: Data)  async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            print("🌐 Отправляем запрос генерации видео: templateId=\(templateId), imageSize=\(imageData.count)")
            videoGenerationProvider.request(.generate(templateId: templateId, imageData: imageData)) { result in
                switch result {
                case .success(let response):
                    print("✅ Получен ответ от API: Status=\(response.statusCode), Data=\(String(data: response.data, encoding: .utf8) ?? "nil")")
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        print("❌ Ошибка декодирования: \(error)")
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    print("❌ Ошибка API запроса: \(error)")
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    // MARK: - Helper method для выполнения запросов
    private func performRequest<T: Decodable>(
        _ request: VideoGenerationService,
        responseType: T.Type
    ) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(request) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(T.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func generateFromImageAndPrompt(imageData: Data, promptText: String, quality: Quality) async throws -> VideoResponse {
        return try await performRequest(
            .generateFromImageAndPrompt(imageData: imageData, promptText: promptText, quality: quality),
            responseType: VideoResponse.self
        )
    }

    func generateVideoWithPrompt(promptText: String, quality: Quality) async throws -> VideoResponse {
        return try await performRequest(
            .textToVideo(text: promptText, quality: quality),
            responseType: VideoResponse.self
        )
    }

    func fetchStatusAIVideo<T: Decodable>(generationId: String) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            print("🔍 Проверяем статус генерации: \(generationId)")
            videoGenerationProvider.request(.fetchStatusVideo(generationId: generationId)) { result in
                switch result {
                case .success(let response):
                    print("📊 Статус ответ: \(response.statusCode), Data: \(String(data: response.data, encoding: .utf8) ?? "nil")")
                    do {
                        let decodedResponse = try JSONDecoder().decode(T.self, from: response.data)
                        print("✅ Статус декодирован: \(decodedResponse)")
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        print("❌ Ошибка декодирования статуса: \(error)")
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    print("❌ Ошибка запроса статуса: \(error)")
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    // MARK: -- Image Generation Provider

    func fetchImageTemplates() async throws -> [ImageTemplateCategory] {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.fetchImageTemplates) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageTemplatesResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse.data.list)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func generateImageWithTemplate(templateId: Int, imageData: Data) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.generateWithTemplate(templateId: templateId, imageData: imageData)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func generateImageWithPrompt(prompt: String) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.generateWithPrompt(prompt: prompt)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateImageWithTemplateAndPrompt(promptText: String, templateId: Int, imageData: Data) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.generateFromImageAndPrompt(imageData: imageData, promptText: promptText)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func fetchImageGenerationStatus(jobId: String) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.fetchGenerationStatus(jobId: jobId)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
  
}


