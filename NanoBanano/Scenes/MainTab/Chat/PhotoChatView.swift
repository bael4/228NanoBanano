//
//  PhotoChatView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 24/12/25.
//

import SwiftUI

struct PhotoChatView: View, KeyboardReadable {
   
    @StateObject private var photoChatViewModel = ChatPhotoViewModel()

    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel

    @State private var prompt: String = ""
    @State private var isKeyboardVisible: Bool = false
    @State private var keyboardHeight: CGFloat = 0
    @State private var showStyleView: Bool = false

    private var trimmedPrompt: String {
        prompt.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var selectedImage: UIImage? {
        photoGenerationViewModel.selectedGalleryImageForPrompt ?? photoGenerationViewModel.selectedCameraImageForPrompt
    }

    var body: some View {
        VStack(spacing: .zero) {
            ZStack {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(photoChatViewModel.items.reversed(), id: \.id) { item in
                            VStack(spacing: 12) {
                                UserBubble(item: item)
                                AssistantBubble(item: item)
                            }
                            .scaleEffect(x: 1, y: -1)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
                .scaleEffect(x: 1, y: -1)
                
                if photoChatViewModel.items.isEmpty {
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
        .imageSelection(viewModel: photoGenerationViewModel, target: .prompt, createType: .photo)
        .sheet(isPresented: $showStyleView, content: {
            BottomPhotoStyleView()
                .presentationDragIndicator(.visible)
                .presentationDetents([.fraction(0.5)])
        })
    }

    private var bottomBar: some View {

        VStack(alignment: .leading, spacing: 8) {

            DividerView()

            addStyleButton

            NanoChatInput(
                text: $prompt,
                selectedImage: selectedImage,
                onAttach: { photoGenerationViewModel.showConfirmation = true },
                onTapImage: {
                    photoGenerationViewModel.selectedGalleryImageForPrompt = nil
                    photoGenerationViewModel.selectedCameraImageForPrompt = nil
                },
                onSend: {
                    let capturedPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !capturedPrompt.isEmpty else { return }
                    
                    let capturedImage = selectedImage // UIImage?
                    
                    prompt = ""
                    photoGenerationViewModel.selectedGalleryImageForPrompt = nil
                    photoGenerationViewModel.selectedCameraImageForPrompt = nil
                    
                    Task {
                        if let image = capturedImage {
                            await photoChatViewModel.generatePhotoFromPromptAndImage(
                                prompt: capturedPrompt,
                                selectedImage: image,
                            )
                        } else {
                            await photoChatViewModel.generatePhotoFromPrompt(prompt: capturedPrompt)
                        }
                    }
                }
            )
            
            generationInfo
            
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, isKeyboardVisible ? 10 : 64)
    }
    
    private var addStyleButton: some View {
        Button(action: {
            showStyleView = true
        }) {
            HStack(spacing: .zero) {
                Image(systemName: "sparkles")
                    .frame(width: 32, height: 32)
                    .font(.system(size: 12, weight: .regular))
                Text("Add style")
                    .font(.system(size: 13, weight: .regular))
            }
            .padding(.leading, 4)
            .padding(.trailing, 8)
            .frame(height: 32)
            .foregroundColor(Colors.label_primaryInverted)
            .background(Colors.primaryGradientHorizontal)
            .cornerRadius(40)
        }
    }
    
    private var generationInfo: some View {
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

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        guard let last = photoChatViewModel.items.last else { return }
        let targetId = "\(last.id)-assistant"
        DispatchQueue.main.async {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(targetId, anchor: .bottom)
            }
        }
    }

}
