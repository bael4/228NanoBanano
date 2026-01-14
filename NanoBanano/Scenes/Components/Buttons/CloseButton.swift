//
//  CloseButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct CloseButton: View {
    var color: Color = Color.clear
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "multiply")
                .frame(width: 32, height: 32)
                .foregroundColor(Colors.white.opacity(0.4))
                .font(.system(size: 22, weight: .regular))
                .background(color)
                .overlay(content: {
                    RoundedRectangle(cornerRadius: 100)
                        .stroke(Colors.white.opacity(0.16), lineWidth: 0.333)
                })
                .clipShape(.circle)
        }
    }
}


