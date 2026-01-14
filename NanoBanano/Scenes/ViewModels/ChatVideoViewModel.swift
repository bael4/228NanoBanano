//
//  ChatGenerationViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 25/12/25.
//

import SwiftUI
import Combine

@MainActor
final class ChatVideoViewModel: ObservableObject {

    @Published var items: [GenerationModel] = []
    @Published var showErrorGeneration: Bool = false

    private let coreDataManager: GenerationCoreDataManager = .shared
    private let videoGenerationManager = VideoGenerationManager()
    private let photoGenerationManager = PhotoGenerationManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        coreDataManager.$savedEntities
            .map { entities in
                entities
                    .filter { $0.generatorMode == .prompt && $0.createType == .video }
                    .sorted { $0.createdAt < $1.createdAt } // для чата: старые сверху
            }
            .receive(on: DispatchQueue.main)
            .assign(to: &$items)
    }
    
    func generateWithPrompt(prompt: String, quality: Quality) async {

        let pendingId = coreDataManager.createPending(
            prompt: prompt,
            generatorMode: .prompt,
            createType: .video
        )

        do {
            let result = try await videoGenerationManager.generateWithPrompt(prompt: prompt, quality: quality, id: pendingId)
            coreDataManager.updateSuccess(id: pendingId, url: result)
        } catch {
            coreDataManager.updateError(id: pendingId, message: error.localizedDescription)
            print(prompt)
            showErrorGeneration = true
        }

    }

    func generateVideoFromPromptAndImage(
        prompt: String,
        selectedImage: UIImage?,
        quality: Quality
    ) async {

        guard let image = selectedImage else {
            showErrorGeneration = true
            return
        }

        let pendingId = coreDataManager.createPending(
            prompt: prompt,
            generatorMode: .prompt,
            createType: .video
        )

        do {
            let result = try await videoGenerationManager.generateFromImageAndPrompt(
                image: image,
                prompt: prompt,
                quality: quality,
                id: pendingId
            )
            coreDataManager.updateSuccess(id: pendingId, url: result)
        } catch {
            coreDataManager.updateError(id: pendingId, message: error.localizedDescription)
            print(prompt)
            showErrorGeneration = true
        }

    }
    
}

