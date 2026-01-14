//
//  VideoPlayerView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import AVFoundation
import Combine
import AVKit

struct VideoPlayerView: UIViewControllerRepresentable {
    let player: AVPlayer
    var resize: Bool
    var muted: Bool = true

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.videoGravity = resize ? .resize : .resizeAspectFill
        controller.showsPlaybackControls = false
        player.isMuted = muted
        player.volume = muted ? 0 : 1
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
        player.isMuted = muted
        player.volume = muted ? 0 : 1
    }
}


