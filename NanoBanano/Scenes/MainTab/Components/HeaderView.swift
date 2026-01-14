//
//  HeaderView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct HeaderView: View {
    
    @EnvironmentObject private var tabViewModel: TabViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject var navigationManager: NavigationManager
    
    @State private var showRefreshAlert: Bool = false

    var body: some View {
        HStack(spacing: .zero) {
            Button {
                showRefreshAlert = true
            } label: {
                Image("actionButton")
            }
            .opacity(tabViewModel.selectedTab == .aiChat ? 1 : 0)
            .disabled(tabViewModel.selectedTab != .aiChat)
            Spacer()
            Text(tabViewModel.selectedTab.title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.white)
                .multilineTextAlignment(.center)
            Spacer()
            if iapViewModel.isSubscribed {
                TokenProButton() {
                    navigationManager.showTokenView = true
                }
            } else {
                ProButton {
                    navigationManager.showSubView = true
                }
            }
        }
        .padding(.horizontal, 16)
        .alert("Refresh chat?", isPresented: $showRefreshAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Ok", role: .destructive) {
                
            }
        } message: {
            Text("You will not be able to restore it after deletion.")
        }
    }

}
