//
//  VideoEffectDetailViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 31/12/25.
//

import SwiftUI
import Combine
import AVFoundation

@MainActor
final class VideoEffectDetailViewModel: ObservableObject {

    // Текущий выбранный эффект (источник истины)
    @Published private(set) var current: VideoTemplate

    init(effect: VideoTemplate) {
        self.current = effect
    }

    func setCurrent(_ effect: VideoTemplate) {
        guard current.id != effect.id else { return }
        current = effect
    }

}

