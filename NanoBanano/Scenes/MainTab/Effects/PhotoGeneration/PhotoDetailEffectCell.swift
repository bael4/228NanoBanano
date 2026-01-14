//
//  PhotoDetailEffectCell.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 20/12/25.
//

import SwiftUI

struct PhotoDetailEffectCell: View {
    
    let effect: ImageTemplateEffect
    let isSelected: Bool

    @State private var image: UIImage?
    @State private var isLoading = true

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let img = image {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if isLoading {
                    ProgressView()
                } else {
                    Color.gray.opacity(0.2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottom) {
            HStack {
                Group {
                    if isSelected {
                        HStack {
                            Text("Selected")
                            Image(systemName: "checkmark")
                        }
                        .foregroundColor(Colors.accent_primary)
                        .font(.system(size: 12, weight: .regular))
                    } else {
                        Text(effect.title)
                            .foregroundColor(Colors.white)
                            .font(.system(size: 12, weight: .regular))
                            .multilineTextAlignment(.leading)
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background { BlurView(style: .dark) }
        }
        .cornerRadius(16)
        .clipped()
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
