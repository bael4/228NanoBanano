//
//  PhotoEffectDetail.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 20/12/25.
//


import SwiftUI
import Lottie

struct PhotoEffectDetail: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel

    @AppStorage("isShowPhotoScrollAnimation") private var isShowScrollAnimation: Bool = true

    @State private var focusedTemplateId: Int? = nil

    @State var effect: ImageTemplateEffect

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            headerView
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(photoGenerationViewModel.selectedImageTemplates.enumerated()), id: \.element.id) { index, template in
                        PreviewImage(effect: template)
                            .frame(width: UIScreen.main.bounds.width - 120)
                            .frame(maxHeight: .infinity)
                            .id(template.id)
                            .cornerRadius(20)
                            .clipped()
                    }
                }
                .scrollTargetLayout()
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                photoGenerationViewModel.categoryScrollManager.updateContentWidth(geometry.size.width)
                                // Учитываем contentMargins: 60pt с каждой стороны = 120pt всего
                                photoGenerationViewModel.categoryScrollManager.updateHorizontalContentMargins(120)
                            }
                            .onChange(of: photoGenerationViewModel.selectedImageTemplates) { _, _ in
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    photoGenerationViewModel.categoryScrollManager.updateContentWidth(geometry.size.width)
                                }
                            }
                    }
                )
            }
            .id(photoGenerationViewModel.selectedImageCategory)
            .contentMargins(.horizontal, 60, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedTemplateId)
            .onScrollPhaseChange { oldPhase, newPhase, context in
                photoGenerationViewModel.categoryScrollManager.handleHorizontalScrollPhaseChange(
                    oldPhase: oldPhase,
                    newPhase: newPhase,
                    context: context
                )
            }
            .onChange(of: focusedTemplateId) { _, newValue in
                photoGenerationViewModel.selectedImageTemplateForGenerate = photoGenerationViewModel.selectedImageTemplates.first(where: { $0.id == newValue })
                if let template = photoGenerationViewModel.selectedImageTemplateForGenerate {
                    effect = template
                }
            }
            
            changeEffectSection
            
            generateButton
                .padding(.horizontal)
                .padding(.bottom, 8)
            
        }
        .background(Colors.background_primary)
        .overlay {
            if isShowScrollAnimation {
                DetailOverlayView(isShowScrollAnimation: $isShowScrollAnimation)
            }
        }
        .onAppear(perform: {
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == photoGenerationViewModel.selectedImageCategory }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
            photoGenerationViewModel.categoryScrollManager.initializeHorizontalScrollState()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedTemplateId = effect.id
            }
        })
        .onChange(of: photoGenerationViewModel.selectedImageCategory) { oldValue, newValue in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == newValue }) {
                    photoGenerationViewModel.selectedImageTemplates = category.effects
                    // Если переключились влево (previous), скроллим к последнему элементу
                    if photoGenerationViewModel.categoryScrollManager.lastSwitchDirection == .previous {
                        focusedTemplateId = category.effects.last?.id
                    } else {
                        // Если переключились вправо (next), скроллим к первому элементу
                        focusedTemplateId = category.effects.first?.id
                    }
                    // Сбрасываем направление после использования
                    photoGenerationViewModel.categoryScrollManager.lastSwitchDirection = nil
                }
            }
            photoGenerationViewModel.categoryScrollManager.resetHorizontalScrollState()
        }
        .onDisappear {
            photoGenerationViewModel.selectedImageTemplateForGenerate = nil
        }
    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showPhotoEffectDetail = false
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
        .padding(.horizontal, 16)
    }
    
    private var changeEffectSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Change effect")
                .foregroundColor(Colors.white)
                .font(.system(size: 20, weight: .semibold))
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
            ScrollViewReader { proxy in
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
                    .background(
                        GeometryReader { geometry in
                            Color.clear
                                .onAppear {
                                    photoGenerationViewModel.categoryScrollManager.updateBottomContentWidth(geometry.size.width)
                                }
                                .onChange(of: photoGenerationViewModel.selectedImageTemplates) { _, _ in
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                        photoGenerationViewModel.categoryScrollManager.updateBottomContentWidth(geometry.size.width)
                                    }
                                }
                        }
                    )
                }
                .scrollTargetBehavior(.viewAligned)
                .onAppear {
                    photoGenerationViewModel.categoryScrollManager.initializeBottomHorizontalScrollState()
                }
                .onChange(of: focusedTemplateId) { _, newId in
                    guard let newId else { return }
                    // Синхронизируем нижний список только если focusedTemplateId изменился из-за скролла верхнего списка
                    // (когда пользователь кликает в нижнем списке, элемент уже виден, скролл не нужен)
                    withAnimation { proxy.scrollTo(newId, anchor: .center) }
                }
                .onChange(of: photoGenerationViewModel.selectedImageCategory) { _, _ in
                    photoGenerationViewModel.categoryScrollManager.resetBottomHorizontalScrollState()
                    // Скроллим к нужному элементу в нижнем списке
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        if let direction = photoGenerationViewModel.categoryScrollManager.lastSwitchDirection {
                            if direction == .previous {
                                if let lastId = photoGenerationViewModel.selectedImageTemplates.last?.id {
                                    withAnimation { proxy.scrollTo(lastId, anchor: .center) }
                                }
                            } else {
                                if let firstId = photoGenerationViewModel.selectedImageTemplates.first?.id {
                                    withAnimation { proxy.scrollTo(firstId, anchor: .center) }
                                }
                            }
                        }
                    }
                }
                .onScrollPhaseChange { oldPhase, newPhase, context in
                    photoGenerationViewModel.categoryScrollManager.handleBottomHorizontalScrollPhaseChange(
                        oldPhase: oldPhase,
                        newPhase: newPhase,
                        context: context
                    )
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private var generateButton: some View {
        Button(action: {
            navigationManager.showPhotoRecommendationForPhoto = true
        }) {
            Text("Add Photo")
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Colors.label_primaryInverted)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(Colors.accent_primary)
                .cornerRadius(40)
        }
    }
    
    struct PreviewImage: View {
        
        @State private var image: UIImage?
        @State private var isLoading = true
        
        let effect: ImageTemplateEffect
        
        var body: some View {
            GeometryReader { geo in
                ZStack {
                    if let img = image {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    } else if isLoading {
                        ProgressView()
                    } else {
                        Color.gray.opacity(0.2)
                        ProgressView()
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                guard let url = URL(string: effect.preview), !effect.preview.isEmpty else {
                    isLoading = false
                    return
                }

                Task {
                    let img = await MediaCacheManager.shared.loadImage(from: url)
                    await MainActor.run {
                        self.image = img
                        self.isLoading = false
                    }
                }
            }
        }
        
    }
    
}
