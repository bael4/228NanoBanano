//
//  BottomPhotoStyleView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 28/12/25.
//

import SwiftUI

struct BottomPhotoStyleView: View {
    
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var focusedTemplateId: Int? = nil

    var body: some View {
        VStack(spacing: 24) {
            
            headerView
                .padding(.top)
            VStack(spacing: 12) {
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
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(photoGenerationViewModel.selectedImageTemplates) { effect in
                            Button {
                                withAnimation(.easeInOut) {
                                    focusedTemplateId = effect.id
                                }
                            } label: {
                                PhotoDetailEffectCell(
                                    effect: effect,
                                    isSelected: focusedTemplateId == effect.id
                                )
                                .frame(width: 96, height: 96, alignment: .center)
                                .id(effect.id)
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
            
            AppButton(title: "Apply") {
                dismiss()
            }
 
        }
        .padding(.horizontal, 16)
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
                dismiss()
            }.opacity(0)
            Spacer()
            Text("Add Style")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Colors.white)
            Spacer()
            CloseButton {
                dismiss()
            }
        }
    }

}
