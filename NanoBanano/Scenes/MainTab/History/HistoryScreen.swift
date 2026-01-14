//
//  HistoryScreen.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 20/12/25.
//


import SwiftUI
import Lottie

struct HistoryScreen: View {
    
    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var tabBarViewModel: TabViewModel

    @State private var columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {

        VStack(spacing: 20) {
            
            SwipeableToggle<CreateType>(selectedOption: $historyViewModel.selectedCreationType)

            if historyViewModel.filteredItems.isEmpty {
                emptySection
            } else {
                contentSection
            }

        }
        .padding(.horizontal, 16)
        .confirmationDialog(
            "Select action", isPresented: $historyViewModel.showConfirmationAlert,
            titleVisibility: .visible,
            actions: {
                Button("Refresh") {
                    guard let item = historyViewModel.selectedItemForAcrtion else { return }
                    coreDataManager.update(id: item.id, isTimerValid: false)
                }
                Button("Delete", role: .destructive) {
                    guard let item = historyViewModel.selectedItemForAcrtion else { return }
                    historyViewModel.removeAll(id: item.id, createType: item.createType)
                }
                Button("Cancel", role: .cancel) { }
        }, message: {
            Text("Add a photo so we can do a cool effect with it")
        })
    }
    
    
    private var contentSection: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(historyViewModel.filteredItems) { item in
                    Button {
                        historyViewModel.selectedItem = item
                        navigationManager.showResultView = true
                    } label: {
                        HistoryItem(item: item)
                            .frame(height: 304)
                    }
                }
            }
        }
        .contentMargins(.bottom, 100, for: .scrollContent)
    }
    
    private var emptySection: some View {
        VStack(alignment: .center, spacing: 20) {
            Spacer()
            LottieView(animation: .named("Empty"))
                .playing(loopMode: .loop)
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
            Text("It’s empty here")
                .foregroundColor(Colors.white)
                .font(.system(size: 20, weight: .semibold))
            Button {
                switch historyViewModel.selectedCreationType {
                case .photo:
                    navigationManager.createType = .photo
                case .video:
                    navigationManager.createType = .video
                }
                tabBarViewModel.selectedTab = .effects
            } label: {
                HStack(spacing: .zero) {
                    Image(systemName: "wand.and.sparkles.inverse")
                    Text("Create")
                }
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Colors.label_primaryInverted)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(Colors.accent_primary)
                .cornerRadius(40)
            }
            Spacer()
        }
    }

}
