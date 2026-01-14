//
//  DetailOverlayView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
// import Lottie // Uncomment when Lottie is added to project

struct DetailOverlayView: View {
    
    @Binding var isShowScrollAnimation: Bool

    var body: some View {
        Image("swipeContent")
            .resizable()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .gesture(
                DragGesture().onChanged { _ in
                    isShowScrollAnimation = false
                }
            )
    }

}


