//
//  EffectsView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//

import SwiftUI

struct EffectsView: View {
    
    @EnvironmentObject private var navigationManager: NavigationManager

    var body: some View {
        
        VStack(spacing: 24) {
            SwipeableToggle<CreateType>(selectedOption: $navigationManager.createType)
                .padding(.horizontal, 16)
            switch navigationManager.createType {
            case .video:
                VideoGenerateSection()
            case .photo:
                PhotoGenerateSection()
            }
        }
    }

}

