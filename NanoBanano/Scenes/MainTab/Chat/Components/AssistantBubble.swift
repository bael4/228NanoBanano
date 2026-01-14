//
//  AssistantBubble.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 28/12/25.
//


import SwiftUI
import AVFoundation

struct AssistantBubble: View {
    let item: GenerationModel
    @State private var image: UIImage?

    @StateObject private var viewModel = AssistantBubbleViewModel()
    @State private var isVisible: Bool = true

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 10) {
                switch item.status {
                case .pending:
                    ZStack {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 240, height: 240)
                        }
                        BackdropView()
                            .blur(radius: 20, opaque: true)
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Generating…")
                                .foregroundColor(Colors.white.opacity(0.7))
                                .font(.system(size: 13))
                        }
                    }
                    .clipped()
                    .cornerRadius(16)

                case .success:
                    switch item.createType {
                    case .photo:
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 240, height: 240)
                        }
                    case .video:
                        successContent
                    }
                case .error:
                    ZStack {
                        if let image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 240, height: 240)
                        }
                        BackdropView()
                            .blur(radius: 20, opaque: true)
                        Text(item.errorText ?? "Generation failed")
                            .foregroundColor(.red.opacity(0.9))
                            .font(.system(size: 13))
                    }
                    .clipped()
                    .cornerRadius(16)
                }
            }
            .padding(12)
            .background(Color.white.opacity(0.06))
            .cornerRadius(18)
            .frame(maxWidth: 300, alignment: .leading)

            Spacer()
        }
        .task {
            if item.status == .success {
                await viewModel.loadVideoIfNeeded(id: item.id)
                // ✅ после загрузки ещё раз: если видим — играем
                if isVisible { viewModel.play() }
            }
        }
        .onAppear(perform: {
            switch item.createType {
            case .photo:
                loadImage()
            case .video:
                loadPreviewImage()
            }
        })
        .onChange(of: item.status) { _, newValue in
            switch item.createType {
            case .photo:
                loadImage()
            case .video:
                Task {
                    if item.status == .success {
                        await viewModel.loadVideoIfNeeded(id: item.id)
                        // ✅ после загрузки ещё раз: если видим — играем
                        if isVisible { viewModel.play() }
                    }
                }
            }
        }
    }

    private func loadPreviewImage() {
        if let path = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: AppConstants.aiPreviewImages
        ) {
            image = CommonManager.shared.loadImage(from: path)
        }
    }
    
    private func loadImage() {
        if let path = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: AppConstants.aiImages
        ) {
            image = CommonManager.shared.loadImage(from: path)
        }
    }

    @ViewBuilder
    private var successContent: some View {
        if viewModel.isLoading {
            loadingPlaceholder
        } else if let player = viewModel.player {
            VideoPlayerView(player: player, resize: true)
                .frame(width: 260, height: 260)
                .cornerRadius(14)
                .onAppear { viewModel.play() }            // ✅ старт
                .onDisappear { viewModel.pause() }        // ✅ пауза если реально исчез
                .onVisibilityChange { visible in          // ✅ пауза при скролле
                    isVisible = visible
                    if visible { viewModel.play() } else { viewModel.pause() }
                }
        } else {
            loadingPlaceholder
        }
    }

    private var loadingPlaceholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .frame(width: 260, height: 260)
            ProgressView()
        }
    }
}