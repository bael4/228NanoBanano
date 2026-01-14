//
//  VideoEffectDetail.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//

import SwiftUI
import AVFoundation
import Lottie

struct VideoEffectDetail: View {

    @StateObject private var viewModel: VideoEffectDetailViewModel

    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    @EnvironmentObject private var navigationManager: NavigationManager

    @AppStorage("isShowVideoScrollAnimation") private var isShowScrollAnimation: Bool = true

    @State private var focusedTemplateId: Int? = nil
    @State private var isFavorite: Bool = false

    init(effect: VideoTemplate) {
        _viewModel = StateObject(wrappedValue: VideoEffectDetailViewModel(effect: effect))
    }

    var body: some View {
        
        VStack(alignment: .leading, spacing: 20) {
            headerView
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(Array(videoGenerationViewModel.selectedVideoTemplates.enumerated()), id: \.element.id) { index, template in
                        VideoPlayerCell(
                            template: template,
                            autoplay: focusedTemplateId == template.id,
                            isActive: focusedTemplateId == template.id
                        )
                        .frame(width: UIScreen.main.bounds.width - 120)
                        .frame(maxHeight: .infinity)
                        .cornerRadius(20)
                        .id(template.id)
                    }
                }
                .scrollTargetLayout()
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .onAppear {
                                videoGenerationViewModel.categoryScrollManager.updateContentWidth(geometry.size.width)
                                // Учитываем contentMargins: 60pt с каждой стороны = 120pt всего
                                videoGenerationViewModel.categoryScrollManager.updateHorizontalContentMargins(120)
                            }
                            .onChange(of: videoGenerationViewModel.selectedVideoTemplates) { _, _ in
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    videoGenerationViewModel.categoryScrollManager.updateContentWidth(geometry.size.width)
                                }
                            }
                    }
                )
            }
            .id(videoGenerationViewModel.selectedVideoCategory)
            .contentMargins(.horizontal, 60, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedTemplateId)
            .onScrollPhaseChange { oldPhase, newPhase, context in
                videoGenerationViewModel.categoryScrollManager.handleHorizontalScrollPhaseChange(
                    oldPhase: oldPhase,
                    newPhase: newPhase,
                    context: context
                )
            }
            .onChange(of: focusedTemplateId) { _, newValue in
                guard let newValue,
                      let t = videoGenerationViewModel.selectedVideoTemplates.first(where: { $0.id == newValue })
                else { return }

                viewModel.setCurrent(t) // ✅ вот здесь всё обновляется
            }

            changeEffectSection
            
            generateButton
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            
        }
        .background(Colors.background_primary)
        .overlay {
            if isShowScrollAnimation {
                DetailOverlayView(isShowScrollAnimation: $isShowScrollAnimation)
            }
        }
        .onAppear(perform: {
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == videoGenerationViewModel.selectedVideoCategory }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
            videoGenerationViewModel.categoryScrollManager.initializeHorizontalScrollState()
            focusedTemplateId = viewModel.current.id
        })
        .onChange(of: videoGenerationViewModel.selectedVideoCategory) { oldValue, newValue in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == newValue }) {
                    videoGenerationViewModel.selectedVideoTemplates = category.templates
                    // Если переключились влево (previous), скроллим к последнему элементу
                    if videoGenerationViewModel.categoryScrollManager.lastSwitchDirection == .previous {
                        focusedTemplateId = category.templates.last?.id
                    } else {
                        // Если переключились вправо (next), скроллим к первому элементу
                        focusedTemplateId = category.templates.first?.id
                    }
                    // Сбрасываем направление после использования
                    videoGenerationViewModel.categoryScrollManager.lastSwitchDirection = nil
                }
            }
            videoGenerationViewModel.categoryScrollManager.resetHorizontalScrollState()
        }
        .onDisappear {
            videoGenerationViewModel.selectedVideoTemplateForGenerate = nil
        }

    }

    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showVideoEffectDetail = false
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

    private var generateButton: some View {
        Button(action: {
            navigationManager.showPhotoRecommendationForVideo = true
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

    private var changeEffectSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Change effect")
                .foregroundColor(Colors.white)
                .font(.system(size: 20, weight: .semibold))
            HorizontalScrollableButtons(
                items: videoGenerationViewModel.videoCategories,
                selectedItem: videoGenerationViewModel.selectedVideoCategory,
                onItemSelected: { categoryId in
                    withAnimation(.spring(duration: 0.25)) {
                        videoGenerationViewModel.selectedVideoCategory = categoryId
                    }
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
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(videoGenerationViewModel.selectedVideoTemplates) { effect in
                            Button {
                                withAnimation(.easeInOut) {
                                    focusedTemplateId = effect.id
                                }
                            } label: {
                                VideoDetailEffectCell(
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
                                    videoGenerationViewModel.categoryScrollManager.updateBottomContentWidth(geometry.size.width)
                                }
                                .onChange(of: videoGenerationViewModel.selectedVideoTemplates) { _, _ in
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                        videoGenerationViewModel.categoryScrollManager.updateBottomContentWidth(geometry.size.width)
                                    }
                                }
                        }
                    )
                }
                .scrollTargetBehavior(.viewAligned)
                .onAppear {
                    videoGenerationViewModel.categoryScrollManager.initializeBottomHorizontalScrollState()
                }
                .onChange(of: focusedTemplateId) { _, newId in
                    guard let newId else { return }
                    // Синхронизируем нижний список только если focusedTemplateId изменился из-за скролла верхнего списка
                    // (когда пользователь кликает в нижнем списке, элемент уже виден, скролл не нужен)
                    withAnimation { proxy.scrollTo(newId, anchor: .center) }
                }
                .onChange(of: videoGenerationViewModel.selectedVideoCategory) { _, _ in
                    videoGenerationViewModel.categoryScrollManager.resetBottomHorizontalScrollState()
                    // Скроллим к нужному элементу в нижнем списке
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        if let direction = videoGenerationViewModel.categoryScrollManager.lastSwitchDirection {
                            if direction == .previous {
                                if let lastId = videoGenerationViewModel.selectedVideoTemplates.last?.id {
                                    withAnimation { proxy.scrollTo(lastId, anchor: .center) }
                                }
                            } else {
                                if let firstId = videoGenerationViewModel.selectedVideoTemplates.first?.id {
                                    withAnimation { proxy.scrollTo(firstId, anchor: .center) }
                                }
                            }
                        }
                    }
                }
                .onScrollPhaseChange { oldPhase, newPhase, context in
                    videoGenerationViewModel.categoryScrollManager.handleBottomHorizontalScrollPhaseChange(
                        oldPhase: oldPhase,
                        newPhase: newPhase,
                        context: context
                    )
                }
            }
        }
        .padding(.horizontal, 16)
    }

}
