//
//  PhotoChatViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 26/12/25.
//

import SwiftUI
import Combine

@MainActor
final class ChatPhotoViewModel: ObservableObject {

    @Published var items: [GenerationModel] = []
    @Published var showErrorGeneration: Bool = false

    private let coreDataManager: GenerationCoreDataManager = .shared
    private let photoGenerationManager = PhotoGenerationManager()
    private var cancellables = Set<AnyCancellable>()

    init() {
        coreDataManager.$savedEntities
            .map { entities in
                entities
                    .filter { $0.generatorMode == .prompt && $0.createType == .photo }
                    .sorted { $0.createdAt < $1.createdAt } // для чата: старые сверху
            }
            .receive(on: DispatchQueue.main)
            .assign(to: &$items)
    }
    
    func generatePhotoFromPromptAndImage(
        prompt: String,
        selectedImage: UIImage?,
    ) async {

        guard let image = selectedImage else {
            showErrorGeneration = true
            return
        }

        let pendingId = coreDataManager.createPending(
            prompt: prompt,
            generatorMode: .prompt,
            createType: .photo
        )

        do {
            let result = try await photoGenerationManager.generateWithPromptAndImage(
                prompt: prompt,
                image: image,
                id: pendingId
            )
            coreDataManager.updateSuccess(id: pendingId, url: result)
        } catch {
            coreDataManager.updateError(id: pendingId, message: error.localizedDescription)
            print(prompt)
            showErrorGeneration = true
        }

    }
    
    func generatePhotoFromPrompt(
        prompt: String
    ) async {
        let pendingId = coreDataManager.createPending(
            prompt: prompt,
            generatorMode: .prompt,
            createType: .photo
        )
        do {
            let result = try await photoGenerationManager.generateWithPrompt(prompt: prompt, id: pendingId)
            coreDataManager.updateSuccess(id: pendingId, url: result)
        } catch {
            coreDataManager.updateError(id: pendingId, message: error.localizedDescription)
            print(prompt)
            showErrorGeneration = true
        }
    }

}
