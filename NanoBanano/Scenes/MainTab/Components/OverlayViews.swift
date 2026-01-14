//
//  OverlayViews.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct OverlayViews: View {

    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var appRateViewModel: AppRateViewModel
    @EnvironmentObject private var tabBarViewModel: TabViewModel
    
    var body: some View {
        Group {

            if navigationManager.showAllVideoEffect {
                AllVideoEffectSection()
            }
//            //
            if navigationManager.showVideoEffectDetail && (videoGenerationViewModel.selectedVideoTemplate != nil) {
                VideoEffectDetail(effect: videoGenerationViewModel.selectedVideoTemplate!)
                    .id(videoGenerationViewModel.selectedVideoTemplate?.id)
            }
//
            if navigationManager.showAllPhotoEffect {
                AllPhotoEffectSection()
            }

            if navigationManager.showPhotoEffectDetail && photoGenerationViewModel.selectedImageTemplate != nil {
                PhotoEffectDetail(effect: photoGenerationViewModel.selectedImageTemplate!)
                    .id(photoGenerationViewModel.selectedImageTemplate?.id)
            }
//            
            if navigationManager.showGenerateWaitView {
                GenerationWaitView(title: tabBarViewModel.selectedTab.title)
            }

            resultViews
            
            if appRateViewModel.showRateUs {
                AppRateView()
            }
        }
    }
    
    private var resultViews: some View {
        Group {
            if let generatedModel = historyViewModel.selectedItem {
                if navigationManager.showResultView {
                    GenerationResultView(item: generatedModel) {
                        historyViewModel.selectedItem = nil
                    }
                    .id(generatedModel.id)
                }
            }
            
            if let generatedModel = videoGenerationViewModel.generatedModel {
                if navigationManager.showResultView {
                    GenerationResultView(item: generatedModel) {
                        videoGenerationViewModel.generatedModel = nil
                    }
                    .id(generatedModel.id)
                }
            }
            
            if let generatedModel = photoGenerationViewModel.generatedModel {
                if navigationManager.showResultView {
                    GenerationResultView(item: generatedModel) {
                        photoGenerationViewModel.generatedModel = nil
                    }
                    .id(generatedModel.id)
                }
            }
        }
    }
}
