//
//  ProButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct ProButton: View {
    
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: .zero) {
                Text("PRO")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Colors.label_primary)
                Image(systemName: "sparkles")
                    .frame(width: 32, height: 32)
            }
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .foregroundColor(Colors.label_primaryInverted)
            .background(Colors.primaryGradientHorizontal)
            .cornerRadius(40)
        }
    }

}


