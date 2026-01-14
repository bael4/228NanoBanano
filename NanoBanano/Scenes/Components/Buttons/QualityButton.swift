//
//  QualityButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct QualityButton: View {

    // MARK: - Dependencies
    @Binding var quality: Quality
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: .zero) {
                Image("arrow.triangle.2.circlepath")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 24, height: 24)
                Text(quality.title)
                    .font(.system(size: 13, weight: .regular))
            }
            .padding(.leading, 4)
            .padding(.trailing, 8)
            .foregroundColor(Colors.label_primaryInverted)
            .background(Colors.accent_primary)
            .cornerRadius(40)
        }
    }

//    var buttonBackground: some View {
//        Group {
//            if isSelected {
//                Colors.accent_primary.opacity(0.8)
//            } else {
//                Colors.accent_secondary
//            }
//        }
//    }
//
//    var buttonBorder: some View {
//        RoundedRectangle(cornerRadius: 12, style: .continuous)
//            .stroke(isSelected ? AnyShapeStyle(Color.clear) : AnyShapeStyle(Colors.white.opacity(0.16)), lineWidth: 2)
//            .animation(.easeInOut(duration: 0.3), value: isSelected)
//    }
    
}


