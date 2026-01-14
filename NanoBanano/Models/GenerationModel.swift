//
//  GenerationModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//


import Foundation
import UIKit

enum GenerationStatus: String {
    case pending
    case success
    case error
}

struct GenerationModel: Identifiable {
 
    var id: String
    var title: String
    var createdAt: Date = .now
    var isReady: Bool = false
    var url: String
    var createType: CreateType
    var generatorMode: GeneratorMode
    var isTimerValid: Bool = false
    var effectId: Int


    // НОВОЕ
    let prompt: String
    let status: GenerationStatus
    let errorText: String?

}

extension GenerationModel {
    init(from entity: GenerationEntity) {
        self.id = entity.id ?? UUID().uuidString
        self.title = entity.title ?? ""
        self.createdAt = entity.createdAt ?? Date()
        self.generatorMode = GeneratorMode(rawValue: entity.generatorMode ?? "") ?? .prompt
        self.createType = CreateType(rawValue: entity.createType ?? "") ?? .video
        self.isTimerValid = entity.isTimerValid
        self.effectId = Int(entity.effectId)
        self.isReady = entity.isReady
        self.url = entity.url ?? ""

        self.prompt = entity.prompt ?? ""
        self.status = GenerationStatus(rawValue: entity.status ?? "") ?? (entity.isReady ? .success : .pending)
        self.errorText = entity.errorText
    }
}
