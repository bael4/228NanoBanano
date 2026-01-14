//
//  AssistantBubbleViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 25/12/25.
//


import AVFoundation
import SwiftUI
import Combine

@MainActor
final class AssistantBubbleViewModel: ObservableObject {
    @Published var player: AVQueuePlayer?
    @Published var isLoading: Bool = false

    private var looper: AVPlayerLooper?

    func loadVideoIfNeeded(id: String) async {
        guard player == nil else { return }
        isLoading = true

        let fileURL: URL? = await Task(priority: .userInitiated) {
            // ⚠️ проверь расширение тут: mov/mp4
            let fileName = "\(id).mov"

            let folder = AppConstants.aiVideos
            let path = CommonManager.shared.getFilePath(fileName: fileName, folder: folder)

            if let path {
                let exists = FileManager.default.fileExists(atPath: path.path)
                print("🎬", fileName, "->", path.path, "exists:", exists)
                return exists ? path : nil
            } else {
                print("🎬 getFilePath returned nil for", fileName)
                return nil
            }
        }.value

        guard let url = fileURL else {
            isLoading = false
            return
        }

        let item = AVPlayerItem(url: url)

        let queue = AVQueuePlayer()
        queue.actionAtItemEnd = .none
        queue.isMuted = true // как в чатах обычно

        self.player = queue
        self.looper = AVPlayerLooper(player: queue, templateItem: item)
        self.isLoading = false

        // ✅ ГАРАНТИРОВАННЫЙ старт
        queue.play()
    }

    func play() { player?.play() }
    func pause() { player?.pause() }
}

