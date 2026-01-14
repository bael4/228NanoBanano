//
//  GenerationWaitView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
 import Lottie

struct GenerationWaitView: View {
    
    @EnvironmentObject private var navigationManager: NavigationManager
    let title: String

    var body: some View {
        VStack(spacing: 20) {

            HStack{
                Spacer()
                CloseButton {
                    navigationManager.showGenerateWaitView = false
                }
            }
            
            Spacer()

             LottieView(animation: .named("Loading"))
                 .playing(loopMode: .loop)
                 .resizable()
                 .scaledToFit()
                 .frame(height: 256)

            VStack(spacing: 6) {
                Text("Generation usually takes about a minute. You can close this screen, the generation will go to «History».")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Colors.white.opacity(0.6))
                    .multilineTextAlignment(.center)
            }
            .padding(16)
            
            Spacer()
            
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
    }

}


