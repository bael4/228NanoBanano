//
//  BackButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct BackButton: View {
    
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 3) {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 20, weight: .semibold))
                Text("Back")
                    .font(.system(size: 17, weight: .regular))
            }
            .foregroundColor(Colors.accent_primary)
            .padding(.vertical, 11)
        }
    }

}


