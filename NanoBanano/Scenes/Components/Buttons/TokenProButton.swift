//
//  TokenProButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct TokenProButton: View {
    
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var tabViewModel: TabViewModel
    
    // Определяем, какие токены показывать в зависимости от текущего экрана
    private var currentTokens: Int {
        switch tabViewModel.selectedTab {
        case .effects:
            return tokenManager.videoAvailableGenerations
        default:
            return tokenManager.imageAvailableGenerations
        }
    }
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: .zero) {
                Text("\(currentTokens)")
                    .font(.system(size: 15, weight: .semibold))
                Image(systemName: "sparkles")
                    .frame(width: 32, height: 32)
            }
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .foregroundColor(Colors.label_primaryInverted)
            .background(Colors.primaryGradientHorizontal)
            .cornerRadius(40)
        }
    }
}


