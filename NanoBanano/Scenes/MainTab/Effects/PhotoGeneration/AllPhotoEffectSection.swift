//
//  AllPhotoEffectSection.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 20/12/25.
//


import SwiftUI

struct AllPhotoEffectSection: View {

    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    
    @State private var columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        
        VStack(spacing: 16) {
            
            headerView
                .padding(.horizontal, 16)
            
            HorizontalScrollableButtons(
                items: photoGenerationViewModel.imageTemplateCategories,
                selectedItem: photoGenerationViewModel.selectedImageCategory,
                onItemSelected: { categoryId in
                    photoGenerationViewModel.selectedImageCategory = categoryId
                }
            ) { category, isSelected in
                Text(category.title)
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
                    ForEach(photoGenerationViewModel.selectedImageTemplates) { effect in
                        Button {
                            photoGenerationViewModel.selectedImageTemplateForGenerate = effect
                            photoGenerationViewModel.selectedImageTemplate = effect
                            navigationManager.showPhotoEffectDetail = true
                        } label: {
                            PhotoEffectCell(effect: effect)
                                .frame(height: 300)
                        }
                    }
                }
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                photoGenerationViewModel.categoryScrollManager.updateContentHeight(geometry.size.height)
                            }
                            .onChange(of: photoGenerationViewModel.selectedImageTemplates) { _, _ in
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    photoGenerationViewModel.categoryScrollManager.updateContentHeight(geometry.size.height)
                                }
                            }
                    }
                )
            }
            .id(photoGenerationViewModel.selectedImageCategory)
            .onScrollPhaseChange { oldPhase, newPhase, context in
                photoGenerationViewModel.categoryScrollManager.handleScrollPhaseChange(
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
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == photoGenerationViewModel.selectedImageCategory }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
            photoGenerationViewModel.categoryScrollManager.initializeScrollState()
        })
        .onChange(of: photoGenerationViewModel.selectedImageCategory) { oldValue, newValue in
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == newValue }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
            photoGenerationViewModel.categoryScrollManager.resetScrollState()
        }

    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showAllPhotoEffect = false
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
