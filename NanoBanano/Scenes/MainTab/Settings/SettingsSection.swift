//
//  SettingsSection.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct SettingsSection: View {

    let title: String
    let items: [SettingsRowType]

    var body: some View {

        VStack(spacing: 12) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Colors.white.opacity(0.8))
                Spacer()
            }
            ForEach(items.indices, id: \.self) { index in
                items[index].view
            }
        }

    }

}
