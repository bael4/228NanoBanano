//
//  VideoPlayerCell.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI
import AVKit
import Combine

struct VideoPlayerCell: View {

    let template: VideoTemplate
    var autoplay: Bool
    var resize: Bool = true
    var isActive: Bool = false

    @State private var player: AVPlayer?
    @State private var previewImage: UIImage?
    @State private var isLoading = false
    @State private var isReady = false
    @State private var statusObserver: NSKeyValueObservation?
    @State private var endTimeObserver: NSObjectProtocol?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 🔹 Превью (всегда есть, мгновенно)
                if let image = previewImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .clipped()
                } else {
                    Colors.black // фон, если нет вообще ничего
                }
                
                // 🔹 Сам плеер
                if let player = player {
                    VideoPlayerView(player: player, resize: resize)
                        .opacity(isReady ? 1 : 0)
                        .animation(.easeInOut(duration: 0.3), value: isReady)
                }
                
                // 🔹 Индикатор активности
                if !isActive {
                    BackdropView()
                        .blur(radius: 20, opaque: true)
                }
                
                // 🔹 Иконка загрузки — только если файла нет локально
                if isLoading {
                    Colors.black.opacity(0.25)
                    ProgressView()
                        .tint(Colors.accent_primary)
                }
            }
        }
        .onAppear {
            Task {
                await loadPreview()
                if autoplay || isActive {
                    await setupVideo()
                }
            }
        }
        .onDisappear {
            Task {
               await cleanup()
            }
        }
        .onChange(of: template.id) { _, _ in
            // Clean up when template changes
            Task {
               await cleanup()
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                // Становимся активными - загружаем видео если еще не загружено
                if player == nil {
                    Task {
                        await setupVideo()
                    }
                } else {
                    player?.play()
                }
            } else {
                // Становимся неактивными - останавливаем воспроизведение
                player?.pause()
            }
        }
        .onChange(of: autoplay) { _, newValue in
            if newValue && isActive {
                if player == nil {
                    Task {
                        await setupVideo()
                    }
                } else {
                    player?.play()
                }
            } else if !newValue {
                player?.pause()
            }
        }
    }

    // MARK: - Setup

    private func loadPreview() async {
        guard let url = URL(string: template.preview), !template.preview.isEmpty else {
            isLoading = false
            return
        }

        Task {
            let frame = await MediaCacheManager.shared.videoPreview(from: url)
            await MainActor.run {
                self.previewImage = frame
                self.isLoading = false
            }
        }
    }

    private func setupVideo() async {
        guard let previewURL = URL(string: template.preview) else { return }
        guard player == nil else { return } // Не загружаем если уже загружено
        
        // Проверяем, есть ли файл в кеше
        if let cachedURL = await MediaCacheManager.shared.fetchMedia(from: previewURL) {
            // 🔸 Уже есть на диске → сразу готовим плеер
            await MainActor.run {
                createPlayer(from: cachedURL, showLoading: false)
            }
        } else {
            // 🔸 Файла нет → показываем загрузку
            await MainActor.run { isLoading = true }
            
            Task.detached(priority: .userInitiated) {
                if let localURL = await MediaCacheManager.shared.fetchMedia(from: previewURL) {
                    await MainActor.run {
                        isLoading = false
                        createPlayer(from: localURL, showLoading: false)
                    }
                } else {
                    await MainActor.run { isLoading = false }
                }
            }
        }
    }
    
    // MARK: - Player
    
    private func createPlayer(from url: URL, showLoading: Bool) {
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        player.actionAtItemEnd = .none
        
        isLoading = showLoading
        isReady = false
        
        // 🔸 Следим за готовностью
        statusObserver = item.observe(\.status, options: [.new]) { _, _ in
            if item.status == .readyToPlay {
                DispatchQueue.main.async {
                    self.isReady = true
                    if self.autoplay && self.isActive {
                        player.play()
                    }
                }
            }
        }
        
        // 🔸 Повтор видео
        endTimeObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            player.seek(to: .zero)
            if self.autoplay && self.isActive {
                player.play()
            }
        }
        
        self.player = player
    }
    
    // MARK: - Cleanup
    
    private func cleanup() async {
        // Clean up observers immediately on main thread
        statusObserver?.invalidate()
        statusObserver = nil
        
        // Remove specific notification observer
        if let endTimeObserver = endTimeObserver {
            NotificationCenter.default.removeObserver(endTimeObserver)
            self.endTimeObserver = nil
        }
        
        // Pause and clean up player
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
    }
}
