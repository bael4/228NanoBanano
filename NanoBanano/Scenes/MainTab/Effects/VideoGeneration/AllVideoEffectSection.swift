//
//  AllVideoEffectSection.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//


import SwiftUI

struct AllVideoEffectSection: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    
    @State private var columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]
    
    var body: some View {
        
        VStack(spacing: 16) {
            
            headerView
                .padding(.horizontal, 16)
            
            HorizontalScrollableButtons(
                items: videoGenerationViewModel.videoCategories,
                selectedItem: videoGenerationViewModel.selectedVideoCategory,
                onItemSelected: { categoryId in
                    videoGenerationViewModel.selectedVideoCategory = categoryId
                }
            ) { category, isSelected in
                Text(category.categoryTitleEn)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(isSelected ? Colors.label_primaryInverted : Colors.white.opacity(0.4))
                    .padding(.vertical, 7)
                    .padding(.horizontal, 16)
                    .background(isSelected ? Colors.accent_primary : Colors.background_primary)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(!isSelected ? Colors.white.opacity(0.16) : Color.clear, lineWidth: 2)
                    )
                    .cornerRadius(24)
            }
            .contentMargins(.horizontal, 16, for: .scrollContent)
            
            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(videoGenerationViewModel.selectedVideoTemplates) { effect in
                        Button {
                            videoGenerationViewModel.selectedVideoTemplate = effect
                            videoGenerationViewModel.selectedVideoTemplateForGenerate = effect
                            navigationManager.showVideoEffectDetail = true
                        } label: {
                            VideoPreviewCell(effect: effect)
                                .frame(height: 309, alignment: .center)
                        }
                    }
                }
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                videoGenerationViewModel.categoryScrollManager.updateContentHeight(geometry.size.height)
                            }
                            .onChange(of: videoGenerationViewModel.selectedVideoTemplates) { _, _ in
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    videoGenerationViewModel.categoryScrollManager.updateContentHeight(geometry.size.height)
                                }
                            }
                    }
                    
                )
            }
//            .id(videoGenerationViewModel.selectedVideoCategory)
            .onScrollPhaseChange { oldPhase, newPhase, context in
                videoGenerationViewModel.categoryScrollManager.handleScrollPhaseChange(
                    oldPhase: oldPhase,
                    newPhase: newPhase,
                    context: context
                )
            }
            .padding(.horizontal, 16)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
        .onAppear(perform: {
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == videoGenerationViewModel.selectedVideoCategory }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
            videoGenerationViewModel.categoryScrollManager.initializeScrollState()
        })
        .onChange(of: videoGenerationViewModel.selectedVideoCategory) { oldValue, newValue in
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == newValue }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
            videoGenerationViewModel.categoryScrollManager.resetScrollState()
        }
        
    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showAllVideoEffect = false
            }
            Spacer()
            Text("Effects")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.white)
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
    }

}

