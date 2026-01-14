//
//  TabBarComponent.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct TabBarComponent: View {
    
    @EnvironmentObject var tabViewModel: TabViewModel
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabBar.allCases, id: \.self) { tab in
                Button {
                    tabViewModel.selectedTab = tab
                } label: {
                    VStack(spacing: .zero) {
                        Image(systemName: tab.iconName)
                            .font(.system(size: 20))
                            .frame(width: 32, height: 32)
                        Text(tab.title)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(tabViewModel.selectedTab == tab ? Colors.accent_primary : Colors.white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 50)
        .background(Colors.background_primary)
    }

}
