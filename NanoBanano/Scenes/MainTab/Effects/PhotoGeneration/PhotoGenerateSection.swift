//
//  PhotoGenerateSection.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI
import AVFoundation
internal import Photos

struct PhotoGenerateSection: View {

    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var permissionManager: PermissionManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel

    private let banners: [Banner] = [
        Banner(id: 1, string: "firstPhotoBanner"),
        Banner(id: 2, string: "secondPhotoBanner"),
        Banner(id: 3, string: "thirdPhotoBanner")
    ]
    
    @State private var focusedBannerId: String? = nil
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {
                bannerSection
                LazyVStack(spacing: 16) {
                    ForEach(photoGenerationViewModel.imageTemplateCategories) { category in
                        Section(header: EffectSectionHeader(title: category.title, completion: {
                            photoGenerationViewModel.selectedImageCategory = category.id
                            navigationManager.showAllPhotoEffect = true
                        }).padding(.horizontal, 16)) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 12) {
                                    ForEach(category.effects) { effect in
                                        Button {
                                            photoGenerationViewModel.selectedImageTemplateForGenerate = effect
                                            photoGenerationViewModel.selectedImageCategory = category.id
                                            photoGenerationViewModel.selectedImageTemplate = effect
                                            navigationManager.showPhotoEffectDetail = true
                                        } label: {
                                            PhotoEffectCell(effect: effect)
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
        .alert(isPresented: $photoGenerationViewModel.showErrorGeneration) {
            Alert(
                title: Text("Generation Failed"),
                message: Text("Something went wrong while generating your content. Please try again later."),
                dismissButton: .default(Text("OK"))
            )
        }
        .sheet(isPresented: $navigationManager.showPhotoRecommendationForPhoto, content: {
            PhotoAddRecommendation(action: {
                photoGenerationViewModel.showConfirmation = true
            })
            .presentationDragIndicator(.visible)
            .presentationDetents([.fraction(0.7)])
        })
        .imageSelection(viewModel: photoGenerationViewModel, target: .general, createType: .photo)
        .onChange(of: photoGenerationViewModel.showGenerationWaitView) { _, newValue in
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
                            navigationManager.showAllPhotoEffect = true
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
