//
//  VideoGenerateSection.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI
import AVFoundation
internal import Photos

struct VideoGenerateSection: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var permissionManager: PermissionManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    
    private let banners: [Banner] = [
        Banner(id: 1, string: "firstPhotoBanner"),
        Banner(id: 2, string: "secondPhotoBanner"),
        Banner(id: 3, string: "thirdPhotoBanner")
    ]

    @State private var focusedBannerId: String? = nil

    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    bannerSection
                    LazyVStack(spacing: 16) {
                        ForEach(videoGenerationViewModel.videoCategories) { category in
                            Section(header: EffectSectionHeader(title: category.categoryTitleEn, completion: {
                                videoGenerationViewModel.selectedVideoCategory = category.id
                                navigationManager.showAllVideoEffect = true
                            }).padding(.horizontal, 16)) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 12) {
                                        ForEach(category.templates) { effect in
                                            Button {
                                                videoGenerationViewModel.selectedVideoTemplateForGenerate = effect
                                                videoGenerationViewModel.selectedVideoCategory = category.id
                                                videoGenerationViewModel.selectedVideoTemplate = effect
                                                navigationManager.showVideoEffectDetail = true
                                            } label: {
                                                VideoPreviewCell(effect: effect)
                                                    .frame(width: 173, height: 309, alignment: .center)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .contentMargins(.horizontal, 16, for: .automatic)
                }
            }
        }
        .alert(isPresented: $videoGenerationViewModel.showErrorGeneration) {
            Alert(
                title: Text("Oops! Something went wrong"),
                message: Text("We couldn't generate your video this time. Don't worry — try again or close this message."),
                dismissButton: .default(Text("OK"))
            )
        }
        .sheet(isPresented: $navigationManager.showPhotoRecommendationForVideo, content: {
            PhotoAddRecommendation(action: {
                videoGenerationViewModel.showConfirmation = true
            })
            .presentationDragIndicator(.visible)
            .presentationDetents([.fraction(0.7)])
        })
        .imageSelection(viewModel: videoGenerationViewModel, target: .general, createType: .video)
        .onChange(of: videoGenerationViewModel.showGenerationWaitView) { _, newValue in
            navigationManager.showGenerateWaitView = newValue
        }

    }

    // MARK: - View Components
    
    private var bannerSection: some View {
        bannerTabView
    }
    
    private var bannerTabView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(banners.enumerated()), id: \.element.string) { index, item in
                    GeometryReader { geometry in
                        VStack(spacing: 0) {
                            Image(item.string)
                                .resizable()
                                .scaledToFill()
                        }
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                    }
                    .frame(width: UIScreen.main.bounds.width - 40)
                    .frame(height: 200)
                    .overlay(alignment: .bottom) {
                        Button(action: {
                            navigationManager.showAllVideoEffect = true
                        }) {
                            Text("Try now")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(Colors.label_primaryInverted)
                                .padding(.horizontal, 16)
                                .frame(height: 32)
                                .background(Colors.accent_primary)
                                .cornerRadius(24)
                        }
                        .padding(.bottom, 8)
                    }
                    .cornerRadius(24)
                    .id(item.string)
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $focusedBannerId)
        .onAppear(perform: {
            focusedBannerId = banners[1].string
        })
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
    }

}
