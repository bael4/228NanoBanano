//
//  VisibleKey.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 25/12/25.
//


import SwiftUI

private struct VisibleKey: PreferenceKey {
    static var defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) { value = nextValue() }
}

extension View {
    /// true если вьюха пересекает экран по вертикали (для ScrollView)
    func onVisibilityChange(_ handler: @escaping (Bool) -> Void) -> some View {
        background(
            GeometryReader { geo in
                let frame = geo.frame(in: .global)
                let screen = UIScreen.main.bounds
                let isVisible = frame.maxY > 0 && frame.minY < screen.height
                Color.clear.preference(key: VisibleKey.self, value: isVisible)
            }
        )
        .onPreferenceChange(VisibleKey.self, perform: handler)
    }
}
