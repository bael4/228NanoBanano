//
//  VideoChatView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 24/12/25.
//

import SwiftUI

struct VideoChatView: View, KeyboardReadable {

    @StateObject private var videoChatViewModel = ChatVideoViewModel()

    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel

    @State private var prompt: String = ""
    @State private var selectedQuality: Quality = .medium
    @State private var isKeyboardVisible: Bool = false
    @State private var keyboardHeight: CGFloat = 0

    private var trimmedPrompt: String {
        prompt.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var selectedImage: UIImage? {
        videoGenerationViewModel.selectedGalleryImageForPrompt ?? videoGenerationViewModel.selectedCameraImageForPrompt
    }

    var body: some View {
        VStack(spacing: .zero) {

            ZStack {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(videoChatViewModel.items.reversed(), id: \.id) { item in
                            VStack(spacing: 12) {
                                UserBubble(item: item)
                                AssistantBubble(item: item)
                            }
                            .scaleEffect(x: 1, y: -1) // переворачиваем bubble обратно
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                .scaleEffect(x: 1, y: -1)

                if videoChatViewModel.items.isEmpty {
                    VStack(spacing: 4) {
                        Text("Bring ideas to life")
                            .foregroundColor(Colors.white)
                            .font(.system(size: 22, weight: .medium))
                        Text("Enter a prompt, set resolution,\nphoto (Optional)")
                            .foregroundColor(Colors.white.opacity(0.4))
                            .font(.system(size: 13, weight: .regular))
                            .multilineTextAlignment(.center)
                    }
                }
            }
            
            bottomBar
        }
        .hideKeyboardOnTap()
        .onReceive(keyboardPublisher) { isKeyboardVisible = $0 }
        .onReceive(keyboardHeightPublisher) { height in
            keyboardHeight = height
        }
        .imageSelection(viewModel: videoGenerationViewModel, target: .prompt, createType: .video)
    }

    private var bottomBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            DividerView()

            QualityButton(quality: $selectedQuality) {
                selectedQuality = (selectedQuality == .medium) ? .high : .medium
            }

            NanoChatInput(
                text: $prompt,
                selectedImage: selectedImage,
                onAttach: { videoGenerationViewModel.showConfirmation = true },
                onTapImage: {
                    videoGenerationViewModel.selectedGalleryImageForPrompt = nil
                    videoGenerationViewModel.selectedCameraImageForPrompt = nil
                },
                onSend: {
                    let capturedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !capturedPrompt.isEmpty else { return }

                    let capturedQuality = selectedQuality
                    let capturedImage = selectedImage

                    // ✅ очистка UI сразу
                    prompt = ""
                    videoGenerationViewModel.selectedGalleryImageForPrompt = nil
                    videoGenerationViewModel.selectedCameraImageForPrompt = nil

                    Task {
                        if let image = capturedImage {
                            await videoChatViewModel.generateVideoFromPromptAndImage(
                                prompt: capturedPrompt,
                                selectedImage: image,
                                quality: capturedQuality
                            )
                        } else {
                            await videoChatViewModel.generateWithPrompt(
                                prompt: capturedPrompt,
                                quality: capturedQuality
                            )
                        }
                    }
                }

            )

            HStack(spacing: 4) {
                Spacer()
                Text("Cost of generation: ")
                    .foregroundColor(Colors.white.opacity(0.4))
                    .font(.system(size: 11, weight: .regular))
                Text("10 tokens")
                    .foregroundColor(Colors.accent_primary)
                    .font(.system(size: 12, weight: .medium))
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, isKeyboardVisible ? 10 : 64)
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        guard let last = videoChatViewModel.items.last else { return }
        let targetId = "\(last.id)-assistant"
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(targetId, anchor: .bottom)
            }
        }
    }

}




