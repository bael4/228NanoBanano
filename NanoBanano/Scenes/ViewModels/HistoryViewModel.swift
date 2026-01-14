//
//  HistoryViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import AVFoundation
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    
    private let coreDataManager: GenerationCoreDataManager = .shared
    private let apiManager = APIManager.shared
    
    @Published var selectedItemForAcrtion: GenerationModel?
    @Published var selectedItem: GenerationModel?
    @Published var selectedCreationType: CreateType = .photo
    
    @Published var showSubview: Bool = false
    @Published var showConfirmationAlert: Bool = false
    
    var filteredItems: [GenerationModel] {
        coreDataManager.savedEntities.filter { item in
            item.createType == selectedCreationType
        }
    }
    
    func removeAll(id: String, createType: CreateType) {
        switch createType {
        case .video:
            coreDataManager.deleteEntities(id: id)
            CommonManager.shared.deleteFile(fileName: "\(id).mov", folder: AppConstants.aiVideos)
        case .photo:
            coreDataManager.deleteEntities(id: id)
            CommonManager.shared.deleteFile(fileName: "\(id).jpeg", folder: AppConstants.aiImages)
        }
        CommonManager.shared.deleteFile(fileName: "\(id).jpeg", folder: AppConstants.aiPreviewImages)
    }
    
}


