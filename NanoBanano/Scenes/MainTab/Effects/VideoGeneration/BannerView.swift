//
//  BannerView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct BannerView: View {
    let banner: Banner
    let index: Int
    let totalPages: Int
    let action: () -> Void
    
    var body: some View {
        Image(banner.string)
            .resizable()
            .scaledToFit()
            .overlay(alignment: .bottom) {
                Button(action: action) {
                    Text("Try Now")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Colors.label_primaryInverted)
                        .frame(width: 120, height: 32)
                        .background(Colors.accent_primary)
                        .cornerRadius(24)
                }
                .padding(.bottom, 8)
            }
    }
}
