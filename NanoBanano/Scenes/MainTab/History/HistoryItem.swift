//
//  HistoryItem.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 20/12/25.
//


import SwiftUI

struct HistoryItem: View {

    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var appRateViewModel: AppRateViewModel

    let item: GenerationModel

    @State private var image: UIImage?
    @State private var timeRemaining: Int = 300
    @State private var timer: Timer?

    var body: some View {

        GeometryReader { geo in

            ZStack(alignment: .top) {
                
                Group {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image("paywallImage")
                            .resizable()
                            .scaledToFill()
                    }
                    
                    if !item.isReady, !item.isTimerValid {
                        ZStack {
                            Color
                                .init(hex: "#252525")
                                .opacity(0.82)
                                .ignoresSafeArea()
                            BackdropView()
                                .blur(radius: 10, opaque: true)
                            VStack(spacing: 12) {
                                ProgressView()
                                    .tint(Colors.accent_primary)
                                Text("Loading…")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Colors.white)
                            }
                        }
                    }
                    
                    if !item.isReady, item.isTimerValid {
                        ZStack {
                            Color
                                .init(hex: "#252525")
                                .opacity(0.82)
                                .ignoresSafeArea()
                            BackdropView()
                                .blur(radius: 10, opaque: true)
                            VStack(spacing: 12) {
                                Text("Generation error")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(Colors.white)
                                Button {
                                    historyViewModel.selectedItemForAcrtion = item
                                    historyViewModel.showConfirmationAlert = true
                                } label: {
                                    HStack(spacing: .zero) {
                                        Image(systemName: "arrow.triangle.2.circlepath")
                                            .frame(width: 24, height: 24)
                                            .font(.system(size: 12, weight: .regular))
                                        Text("Read more")
                                            .font(.system(size: 13, weight: .regular))
                                    }
                                    .padding(.vertical, 4)
                                    .padding(.leading, 4)
                                    .padding(.trailing, 8)
                                    .foregroundColor(Colors.label_primaryInverted)
                                    .background(Colors.accent_primary)
                                    .cornerRadius(24)
                                }
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .overlay(alignment: .bottomLeading, content: {
                if item.isReady {
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Colors.white)
                        .lineLimit(1)
                        .padding(8)
                }
            })
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Colors.white.opacity(0.24), lineWidth: 1))
            .cornerRadius(24)
            .onChange(of: item.isReady) { oldValue, newValue in
                if newValue {
                    stopTimer()
                    coreDataManager.update(id: item.id, isTimerValid: true)
                    appRateViewModel.incrementVideoGeneration()
                    switch item.createType {
                    case .photo:
                        loadImage(folder: AppConstants.aiImages)
                    case .video:
                        loadImage(folder: AppConstants.aiPreviewImages)
                    }
                }
            }
            .onChange(of: item.isTimerValid) { oldValue, newValue in
                if !newValue {
                    startTimer()
                }
            }
            .onAppear {
                if !item.isReady, !item.isTimerValid {
                    startTimer()
                }
                switch item.createType {
                case .photo:
                    if item.isReady {
                        loadImage(folder: AppConstants.aiImages)
                    } else {
                        loadImage(folder: AppConstants.aiPreviewImages)
                    }
                case .video:
                    loadImage(folder: AppConstants.aiPreviewImages)
                }
            }
        }
    }
    
    // MARK: - Computed Properties

    private var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Timer Methods

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopTimer()
                Task { @MainActor in
                    coreDataManager.update(id: item.id, isTimerValid: true)
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func loadImage(folder: String) {
        if let imagePath = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: folder) {
            if let image = CommonManager.shared.loadImage(from: imagePath) {
                self.image = image
            }
        }
    }

}
