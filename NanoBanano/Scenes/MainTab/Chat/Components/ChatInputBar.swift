//
//  ChatInputBar.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 24/12/25.
//


import SwiftUI
import UIKit

// MARK: - NanoChatInput

struct NanoChatInput: View, KeyboardReadable {

    @Binding var text: String

    var placeholder: String = "Label"
    var selectedImage: UIImage?
    var onAttach: () -> Void
    var onTapImage: () -> Void
    var onSend: () -> Void

    private let minBarHeight: CGFloat = 56
    private let maxBarHeight: CGFloat = 112

    @State private var measuredTextHeight: CGFloat = 22
    @State private var isKeyboardVisible: Bool = false
    @FocusState private var isFocused: Bool

    private var canSend: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            if (selectedImage != nil) {
                imagePreview
            } else {
                attachButton
            }
            ZStack(alignment: .leading) {
                AutoSizingTextView(
                    text: $text,
                    measuredHeight: $measuredTextHeight,
                    minHeight: 22,
                    maxHeight: maxTextHeight
                )
                .frame(height: clampedTextHeight)
                
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Colors.white.opacity(0.4))
                }
            }
            .frame(height: clampedTextHeight)
            
            sendButton
        }
        .padding(8)
        .frame(height: clampedBarHeight)
        .onReceive(keyboardPublisher) { newValue in
            isKeyboardVisible = newValue
        }
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
        .overlay(
           borderColor
        )
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused.toggle()
        }
        .animation(.easeOut(duration: 0.15), value: clampedBarHeight)
        .animation(.easeOut(duration: 0.15), value: isFocused)
    }

    private var borderColor: some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .stroke(isKeyboardVisible ? Colors.accent_primary : Color.white.opacity(0.24), lineWidth:(
                isKeyboardVisible ? 0.67 : canSend ? 1 : 0.24)
            )
    }

    private var maxTextHeight: CGFloat {
        // тексту оставляем место: bar(max 112) - (верх/низ паддинги) - (небольшой запас)
        maxBarHeight - 32
    }

    private var clampedTextHeight: CGFloat {
        min(max(measuredTextHeight, 22), maxTextHeight)
    }

    private var clampedBarHeight: CGFloat {
        let proposed = clampedTextHeight + 32 // padding сверху/снизу 16+16
        return min(max(proposed, minBarHeight), maxBarHeight)
    }

    private var attachButton: some View {
        Button(action: onAttach) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.10))

                Image(systemName: "paperclip")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
            }
            .frame(width: 44, height: 44)
        }
        .cornerRadius(8)
    }

    private var sendButton: some View {
        Button {
            guard canSend else { return }
            onSend()
        } label: {
            Image(systemName: "paperplane.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(canSend ? 0.9 : 0.35))
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .disabled(!canSend)
    }

    private var imagePreview: some View {
        Button(action: onTapImage) {
            ZStack {
                Image(uiImage: selectedImage!)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                Colors.black.opacity(0.4)
                    .frame(width: 40, height: 40)
                Image(systemName: "trash.circle")
                    .frame(width: 20, height: 20)
                    .foregroundColor(Colors.white)
                    .font(.system(size: 16, weight: .semibold))
            }
            .cornerRadius(8)
            .clipped()
        }
    }

}

// MARK: - UITextView wrapper (auto-grow then scroll)

struct AutoSizingTextView: UIViewRepresentable {
    @Binding var text: String
    @Binding var measuredHeight: CGFloat

    let minHeight: CGFloat
    let maxHeight: CGFloat

    func makeUIView(context: Context) -> UITextView {
        let tv = UITextView()
        tv.backgroundColor = .clear
        tv.font = UIFont.systemFont(ofSize: 17)
        tv.textColor = .label
        tv.isScrollEnabled = false
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.delegate = context.coordinator

        // Чтобы “Enter” делал перенос строки
        tv.returnKeyType = .default

        // Прикладной UX:
        tv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        tv.setContentHuggingPriority(.defaultLow, for: .horizontal)

        return tv
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }

        recalcHeight(view: uiView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    private func recalcHeight(view: UITextView) {
        // sizeThatFits даёт корректную высоту контента
        let size = view.sizeThatFits(CGSize(width: view.bounds.width, height: .greatestFiniteMagnitude))
        let newHeight = max(minHeight, min(size.height, maxHeight))

        // Включаем скролл после достижения maxHeight
        view.isScrollEnabled = size.height > maxHeight + 1

        if measuredHeight != newHeight {
            DispatchQueue.main.async {
                measuredHeight = newHeight
            }
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        let parent: AutoSizingTextView

        init(parent: AutoSizingTextView) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
            parent.recalcHeight(view: textView)
        }
    }
}

