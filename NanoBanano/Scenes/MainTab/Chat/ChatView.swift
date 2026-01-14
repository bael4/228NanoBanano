//
//  ChatView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 24/12/25.
//

import SwiftUI

struct ChatView: View {
    
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @State private var createType: CreateType = .photo
    
    var body: some View {

        VStack(spacing: 8) {

            SwipeableToggle<CreateType>(selectedOption: $createType)
                .padding(.horizontal, 16)
            
            switch createType {
            case .video:
                VideoChatView()
            case .photo:
                PhotoChatView()
            }

        }

    }
}
