//
//  SettingsRow.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct SettingsRow: View {

    let icon: String
    let text: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .frame(width: 24, height: 24)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Colors.accent_primary)
                Text(text)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Colors.white)
                Spacer()
                Image(systemName: "chevron.right")
                    .renderingMode(.template)
                    .foregroundColor(Colors.accent_primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
        }
//        .background(Colors.accent_secondary, in: RoundedRectangle(cornerRadius: 40))
    }

}
