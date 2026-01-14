//
//  GenerationCoreDataManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation
import CoreData
import Combine

@MainActor
class GenerationCoreDataManager: ObservableObject {

    static let shared = GenerationCoreDataManager()

    @Published var savedEntities: [GenerationModel] = []
    let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(name: "Generation")
        container.loadPersistentStores { _, error in
            if let error { debugPrint("CoreData load error: \(error)") }
        }
        fetchSavedEntities()
    }

    func fetchSavedEntities() {
        let request = NSFetchRequest<GenerationEntity>(entityName: "GenerationEntity")
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        request.sortDescriptors = [sortDescriptor]
        do {
            let entities = try container.viewContext.fetch(request)
            savedEntities = entities.map { GenerationModel(from: $0) }
        } catch {
            debugPrint("Error fetching: \(error)")
        }
    }
    
    func addNewEntity(item: GenerationModel) -> GenerationModel {
        let newEntity = GenerationEntity(context: container.viewContext)
        newEntity.id = item.id
        newEntity.title = item.title
        newEntity.createdAt = item.createdAt
        newEntity.generatorMode = item.generatorMode.rawValue
        newEntity.createType = item.createType.rawValue
        newEntity.isTimerValid = item.isTimerValid
        saveEntities()
        return item
    }

    func update(id: String, url: String) {
        guard let entity = findEntityById(id: id) else { return }
        entity.isReady = true
        entity.url = url
        saveEntities()
        debugPrint("Updated BestEntity with id: \(id)")
    }

    func update(id: String, isTimerValid: Bool) {
        guard let entity = findEntityById(id: id) else { return }
        entity.isTimerValid = isTimerValid
        saveEntities()
        debugPrint("Updated BestEntity with id: \(id)")
    }

    // MARK: - Chat creation (pending)

    func createPending(
        prompt: String,
        generatorMode: GeneratorMode,
        createType: CreateType,
        title: String = ""
    ) -> String {
        let e = GenerationEntity(context: container.viewContext)
        e.id = UUID().uuidString
        e.title = prompt
        e.createdAt = Date()
        e.generatorMode = generatorMode.rawValue
        e.createType = createType.rawValue
        e.isTimerValid = true

        // NEW:
        e.prompt = prompt
        e.status = GenerationStatus.pending.rawValue
        e.errorText = nil

        // old:
        e.isReady = false
        e.url = nil

        saveEntities()
        return e.id ?? ""
    }

    func updateSuccess(id: String, url: String) {
        guard let e = findEntityById(id: id) else { return }
        e.isReady = true
        e.url = url
        e.status = GenerationStatus.success.rawValue
        e.errorText = nil
        saveEntities()
    }

    func updateError(id: String, message: String) {
        guard let e = findEntityById(id: id) else { return }
        e.isReady = false
        e.status = GenerationStatus.error.rawValue
        e.errorText = message
        saveEntities()
    }

    func findEntityById(id: String) -> GenerationEntity? {
        let request = NSFetchRequest<GenerationEntity>(entityName: "GenerationEntity")
        request.predicate = NSPredicate(format: "id == %@", id)
        do {
            return try container.viewContext.fetch(request).first
        } catch {
            debugPrint("findEntityById error: \(error)")
            return nil
        }
    }

    func saveEntities() {
        do {
            try container.viewContext.save()
            fetchSavedEntities()
        } catch {
            debugPrint("Error saving data: \(error)")
        }
    }

    func deleteEntities(id: String) {
        if let entityToDelete = findEntityById(id: id) {
            container.viewContext.delete(entityToDelete)
        }
        saveEntities()
    }
}


