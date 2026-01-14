//
//  CopyButton.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI

struct CopyButton: View {
    
    let isEnable: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "document.on.document")
                .frame(width: 32, height: 32)
                .foregroundColor(Colors.white)
                .font(.system(size: 12, weight: .regular))
                .background(Colors.white.opacity(0.12))
                .clipShape(.circle)
        }
    }
}


