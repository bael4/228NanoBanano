//
//  PlayerHolder.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 26/12/25.
//


import AVFoundation
import Combine

@MainActor
final class PlayerHolder: ObservableObject {
    @Published var player: AVPlayer?
    private var statusCancellable: AnyCancellable?

    func set(url: URL) {
        if let current = (player?.currentItem?.asset as? AVURLAsset)?.url, current == url { return }
        player = AVPlayer(playerItem: AVPlayerItem(url: url))
        player?.actionAtItemEnd = .pause
    }
    
    func reset() {
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
    }
    
    func play() { player?.play() }
    func pause() { player?.pause() }
}
