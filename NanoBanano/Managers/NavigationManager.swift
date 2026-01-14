//
//  NavigationManager.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import Combine

final class NavigationManager: ObservableObject {
    
    static let shared = NavigationManager()
    
    @Published var createType: CreateType = .photo
    
    @Published var showSubView: Bool = false
    @Published var showTokenView: Bool = false
    @Published var showSettingsView: Bool = false
    
    @Published var showPhotoRecommendation: Bool = false
    @Published var showPhotoRecommendationForVideo: Bool = false
    @Published var showPhotoRecommendationForPhoto: Bool = false
    
    @Published var showGenerateWaitView: Bool = false
    
    @Published var showAllVideoEffect: Bool = false
    @Published var showVideoEffectDetail: Bool = false
    
    @Published var showAllPhotoEffect: Bool = false
    @Published var showPhotoEffectDetail: Bool = false
    
    @Published var showResultView: Bool = false
}

