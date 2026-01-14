//
//  SwipeableToggle.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct SwipeableToggle<T: CaseIterable & Hashable & Equatable>: View {
    
    @Binding var selectedOption: T
    @Namespace private var animation
    
    let options: [T]
    let iconProvider: (T) -> String?
    let titleProvider: (T) -> String
    let onSwipeLeft: (T) -> T?
    let onSwipeRight: (T) -> T?
    
    init(
        selectedOption: Binding<T>,
        options: [T] = Array(T.allCases),
        iconProvider: @escaping (T) -> String? = { _ in nil },
        titleProvider: @escaping (T) -> String = { "\($0)" },
        onSwipeLeft: @escaping (T) -> T? = { _ in nil },
        onSwipeRight: @escaping (T) -> T? = { _ in nil }
    ) {
        self._selectedOption = selectedOption
        self.options = options
        self.iconProvider = iconProvider
        self.titleProvider = titleProvider
        self.onSwipeLeft = onSwipeLeft
        self.onSwipeRight = onSwipeRight
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                HStack(spacing: .zero) {
                    HStack(spacing: 4) {
                        if let icon = iconProvider(option) {
                            Image(systemName: icon)
                                .renderingMode(.template)
                                .frame(width: 24, height: 24)
                        }
                        Text(titleProvider(option))
                    }
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(selectedOption == option ? Colors.label_primaryInverted : Colors.white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background {
                        if selectedOption == option {
                            RoundedRectangle(cornerRadius: 32)
                                .fill(Colors.accent_primary)
                                .matchedGeometryEffect(id: "toggle", in: animation)
                        }
                    }
                    .padding(4)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            selectedOption = option
                        }
                    }
                }
            }
        }
        .background(Colors.accentGrey, in: RoundedRectangle(cornerRadius: 32))
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { value in
                    withAnimation(.spring()) {
                        if value.translation.width > -30 {
                            // свайп влево
                            if let newOption = onSwipeLeft(selectedOption) {
                                selectedOption = newOption
                            }
                        } else if value.translation.width < 30 {
                            // свайп вправо
                            if let newOption = onSwipeRight(selectedOption) {
                                selectedOption = newOption
                            }
                        }
                    }
                }
        )
    }
}

// MARK: - Convenience initializer for GeneratorMode

extension SwipeableToggle where T == GeneratorMode {
    init(selectedOption: Binding<GeneratorMode>) {
        self.init(
            selectedOption: selectedOption,
            iconProvider: { $0.icon },
            titleProvider: { $0.rawValue },
            onSwipeLeft: { current in
                if current == .templates { return .prompt }
                return nil
            },
            onSwipeRight: { current in
                if current == .prompt { return .templates }
                return nil
            }
        )
    }
}

extension SwipeableToggle where T == CreateType {
    init(selectedOption: Binding<CreateType>) {
        self.init(
            selectedOption: selectedOption,
            iconProvider: { $0.icon },
            titleProvider: { $0.title },
            onSwipeLeft: { current in
                let all = CreateType.allCases
                guard let i = all.firstIndex(of: current), i + 1 < all.count else { return nil }
                return all[i + 1]
            },
            onSwipeRight: { current in
                let all = CreateType.allCases
                guard let i = all.firstIndex(of: current), i - 1 >= 0 else { return nil }
                return all[i - 1]
            }
        )
    }
}
