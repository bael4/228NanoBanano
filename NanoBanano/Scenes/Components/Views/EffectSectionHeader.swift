//
//  EffectSectionHeader.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 19/12/25.
//

import SwiftUI

struct EffectSectionHeader: View {
    
    let title: String
    let completion: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Colors.white)
            Spacer()
            Button(action: completion) {
                HStack(spacing: .zero) {
                    Text("See all")
                        .font(.system(size: 13, weight: .regular))
                    Image(systemName: "chevron.right")
                        .frame(width: 24, height: 24)
                        .font(.system(size: 12, weight: .regular))
                }
                .padding(.leading, 10)
                .padding(.trailing, 4)
                .padding(.vertical, 4)
                .foregroundColor(Colors.accent_primary)
                .overlay(
                    RoundedRectangle(cornerRadius: 40)
                        .stroke(Colors.white.opacity(0.16), lineWidth: 1)
                )
            }
        }
    }
}
