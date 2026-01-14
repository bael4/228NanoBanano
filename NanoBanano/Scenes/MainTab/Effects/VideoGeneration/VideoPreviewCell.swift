//
//  VideoPreviewCell.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct VideoPreviewCell: View {
    
    let effect: VideoTemplate

    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var isFavorite: Bool = false
    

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
        .overlay(alignment: .top) {
            Image("topCardShadow")
        }
        .overlay(alignment: .bottom) {
            HStack {
                Text("\(effect.id)")
                Text(effect.title)
                    .foregroundColor(Colors.white)
                    .font(.system(size: 12, weight: .regular))
                    .lineLimit(1)
                    .fixedSize()
                Spacer()
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 8)
            .background { BlurView(style: .dark) }
        }
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Colors.white.opacity(0.24), lineWidth: 1))
        .cornerRadius(24)
        .clipped()
        .onAppear {
            
            guard image == nil else { return }
            
            guard let url = URL(string: effect.preview), !effect.preview.isEmpty else {
                isLoading = false
                return
            }

            Task {
                let frame = await MediaCacheManager.shared.videoPreview(from: url)
                await MainActor.run {
                    self.image = frame
                    self.isLoading = false
                }
            }
        }
    }
    
}
