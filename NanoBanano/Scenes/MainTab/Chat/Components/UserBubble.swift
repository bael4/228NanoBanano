//
//  UserBubble.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 28/12/25.
//

import SwiftUI

struct UserBubble: View {
    
    let item: GenerationModel
    
    @State private var image: UIImage?

    var body: some View {
        HStack {
            Spacer()
            VStack(alignment: .leading, spacing: 8) {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 240, height: 240)
                        .clipped()
                        .cornerRadius(16)
                }
                
                Text(item.prompt)
                    .foregroundColor(Colors.white)
                    .font(.system(size: 13, weight: .regular))
            }
            .padding(12)
            .background(Color.white.opacity(0.10))
            .cornerRadius(18)
            .frame(maxWidth: 300, alignment: .trailing)
        }
        .onAppear {
            loadImage()
        }
    }
    
    private func loadImage() {
        if let path = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: AppConstants.aiPreviewImages
        ) {
            image = CommonManager.shared.loadImage(from: path)
        }
    }
}
