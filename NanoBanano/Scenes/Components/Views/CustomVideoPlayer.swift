//
//  CustomVideoPlayer.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 26/12/25.
//


import SwiftUI
import Combine
import AVFoundation

struct CustomVideoPlayer: View {
    let player: AVPlayer
    var resize: Bool = true
    var autoplay: Bool = false

    @State private var showPlayControls = false
    @State private var isPlaying = false
    @State private var timeoutTask: DispatchWorkItem?
    @State private var isLoading = true

    @State private var playerStatusCancellable: AnyCancellable?
    @State private var endObserver: NSObjectProtocol?
    @State private var observedItem: ObjectIdentifier?

    var body: some View {
        ZStack {
            VideoPlayerView(player: player, resize: resize)
                .opacity(isLoading ? 0 : 1)

            Button { togglePlayPause() } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.title)
                    .foregroundColor(Colors.white)
                    .padding()
                    .background(Circle().fill(Colors.black.opacity(0.35)))
            }
            .opacity(showPlayControls ? 1 : 0)
        }
        .onAppear {
            setupObserversIfNeeded()

            if autoplay {
                play()
            }
        }
        .onDisappear {
            // ВАЖНО: не делай агрессивный cleanup на каждый исчез,
            // иначе при любом UI-апдейте будет "сброс"
            // Лучше паузим, а cleanup делаем при смене item или деинициализации.
            pause()
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) { showPlayControls.toggle() }
            if isPlaying { timeOutControls() }
        }
    }

    private func setupObserversIfNeeded() {
        guard let item = player.currentItem else { return }
        let id = ObjectIdentifier(item)
        guard observedItem != id else { return }
        observedItem = id

        // сброс старых (на случай смены item)
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        playerStatusCancellable?.cancel()

        isLoading = true

        playerStatusCancellable = item.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { status in
                if status == .readyToPlay { self.isLoading = false }
            }

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            player.seek(to: .zero)
            if autoplay {
                player.play()
                isPlaying = true
                timeOutControls()
            } else {
                isPlaying = false
                showPlayControls = true
            }
        }
    }

    private func togglePlayPause() { isPlaying ? pause() : play() }

    private func play() {
        player.play()
        isPlaying = true
        timeOutControls()
    }

    private func pause() {
        player.pause()
        timeoutTask?.cancel()
        isPlaying = false
    }

    private func timeOutControls() {
        timeoutTask?.cancel()
        let task = DispatchWorkItem {
            withAnimation(.easeInOut(duration: 0.35)) { showPlayControls = false }
        }
        timeoutTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: task)
    }
}
