//
//  MediaCacheStorage.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation
import Combine
import UIKit
import AVFoundation

//enum MediaCacheStorage {
//    case temporary
//    case persistent
//}
//
//final class MediaCacheManager {
//    static let shared = MediaCacheManager()
//    
//    private init() {}
//    
//    private let imageCache = NSCache<NSURL, UIImage>()
//    private let videoFrameCache = NSCache<NSURL, UIImage>()
//    private var ongoingTasks: [URL: Task<URL?, Never>] = [:]
//    private let syncQueue = DispatchQueue(label: "MediaCacheManager.SyncQueue")
//    
//    func cachedImage(for url: URL) -> UIImage? {
//        imageCache.object(forKey: url.normalized)
//    }
//    
//    func cachedVideoFrame(for url: URL) -> UIImage? {
//        videoFrameCache.object(forKey: url.normalized)
//    }
//    
//    func storeImage(_ image: UIImage, for url: URL) {
//        imageCache.setObject(image, forKey: url.normalized)
//    }
//    
//    func storeFrame(_ image: UIImage, for url: URL) {
//        videoFrameCache.setObject(image, forKey: url.normalized)
//    }
//    
//    @discardableResult
//    func fetchMedia(from url: URL,
//                    storeTo disk: Bool = true,
//                    storage: MediaCacheStorage = .temporary) async -> URL? {
//        let destination = localURL(for: url, storage: storage)
//        
//        if FileManager.default.fileExists(atPath: destination.path) {
//            if let data = try? Data(contentsOf: destination),
//               let image = UIImage(data: data) {
//                self.storeImage(image, for: url)
//            }
//            return destination
//        }
//        
//        var shouldStart = false
//        syncQueue.sync {
//            shouldStart = ongoingTasks[url] == nil
//        }
//        
//        if !shouldStart {
//            return await ongoingTasks[url]?.value
//        }
//        
//        let task = Task { () -> URL? in
//            defer {
//                syncQueue.sync {
//                    ongoingTasks[url] = nil
//                }
//            }
//            
//            do {
//                let (data, _) = try await URLSession.shared.data(from: url)
//                if disk {
//                    try data.write(to: destination, options: .atomic)
//                }
//                
//                if let image = UIImage(data: data) {
//                    self.storeImage(image, for: url)
//                }
//                
//                return destination
//            } catch {
//                print("Download failed: \(error.localizedDescription)")
//                return nil
//            }
//        }
//        
//        syncQueue.sync {
//            ongoingTasks[url] = task
//        }
//        
//        return await task.value
//    }
//    
//    func generateVideoPreview(from localURL: URL, storeTo cache: Bool = true) async -> UIImage? {
//        if let cached = cachedVideoFrame(for: localURL) {
//            return cached
//        }
//        
//        let asset = AVURLAsset(url: localURL)
//        let generator = AVAssetImageGenerator(asset: asset)
//        generator.appliesPreferredTrackTransform = true
//        generator.maximumSize = CGSize(width: 400, height: 400)
//        
//        let time = CMTime(seconds: 0.0, preferredTimescale: 600)
//        do {
//            let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
//            let frame = UIImage(cgImage: cgImage)
//            if cache {
//                storeFrame(frame, for: localURL)
//            }
//            return frame
//        } catch {
//            print("Failed to generate frame: \(error.localizedDescription)")
//            return nil
//        }
//    }
//    
//    func localURL(for url: URL, storage: MediaCacheStorage) -> URL {
//        let filename = url.deletingQuery().lastPathComponent
//        let base: URL
//        
//        switch storage {
//        case .temporary:
//            base = FileManager.default.temporaryDirectory
//        case .persistent:
//            let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
//                .appendingPathComponent("MediaCache", isDirectory: true)
//            if !FileManager.default.fileExists(atPath: dir.path) {
//                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
//            }
//            base = dir
//        }
//        
//        return base.appendingPathComponent(filename)
//    }
//}

import Foundation
import UIKit
import AVFoundation
import CryptoKit

// MARK: - Hash helper

extension String {
    var sha256: String {
        let data = Data(self.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}

// MARK: - MediaCacheManager PRO

actor MediaCacheManager {

    static let shared = MediaCacheManager()
    private init() {}

    // MARK: - Memory cache
    private let imageCache = NSCache<NSString, UIImage>()
    private let videoPreviewCache = NSCache<NSString, UIImage>()

    // MARK: - Deduplication (не качать / не генерить дважды)
    private var downloadTasks: [String: Task<URL?, Never>] = [:]
    private var previewTasks: [String: Task<UIImage?, Never>] = [:]

    // MARK: - Public API

    /// Скачать медиа (или вернуть из диска)
    func fetchMedia(from remoteURL: URL) async -> URL? {
        let key = cacheKey(for: remoteURL)
        let fileURL = localFileURL(for: key, ext: remoteURL.pathExtension)

        // 1. Уже есть на диске
        if FileManager.default.fileExists(atPath: fileURL.path) {
            return fileURL
        }

        // 2. Уже скачивается — ждём
        if let task = downloadTasks[key] {
            return await task.value
        }

        // 3. Создаём новую загрузку
        let task = Task<URL?, Never> {
            defer { downloadTasks[key] = nil }

            do {
                let (data, _) = try await URLSession.shared.data(from: remoteURL)
                try ensureDirectory(for: fileURL)
                try data.write(to: fileURL, options: .atomic)
                return fileURL
            } catch {
                print("[MediaCache] ❌ download failed:", error.localizedDescription)
                return nil
            }
        }

        downloadTasks[key] = task
        return await task.value
    }

    /// Загрузить изображение (memory + disk)
    func loadImage(from remoteURL: URL) async -> UIImage? {
        let key = cacheKey(for: remoteURL)

        if let cached = imageCache.object(forKey: key as NSString) {
            return cached
        }

        guard let localURL = await fetchMedia(from: remoteURL),
              let data = try? Data(contentsOf: localURL),
              let image = UIImage(data: data) else {
            return nil
        }

        imageCache.setObject(image, forKey: key as NSString)
        return image
    }

    /// Сгенерировать preview кадр для видео
    func videoPreview(
        from remoteURL: URL,
        maxSize: CGSize = CGSize(width: 400, height: 400),
        at seconds: Double = 0.0
    ) async -> UIImage? {

        let key = cacheKey(for: remoteURL)

        // 1. В памяти
        if let cached = videoPreviewCache.object(forKey: key as NSString) {
            return cached
        }

        // 2. Уже генерируется
        if let task = previewTasks[key] {
            return await task.value
        }

        // 3. Генерация
        let task = Task<UIImage?, Never> {
            defer { previewTasks[key] = nil }

            guard let localURL = await fetchMedia(from: remoteURL) else {
                return nil
            }

            let asset = AVURLAsset(url: localURL)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            generator.maximumSize = maxSize

            let time = CMTime(seconds: seconds, preferredTimescale: 600)

            do {
                let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
                let image = UIImage(cgImage: cgImage)
                videoPreviewCache.setObject(image, forKey: key as NSString)
                return image
            } catch {
                print("[MediaCache] ❌ preview failed:", error.localizedDescription)
                return nil
            }
        }

        previewTasks[key] = task
        return await task.value
    }

    // MARK: - Helpers

    /// URL → HASH
    private func cacheKey(for url: URL) -> String {
        let data = Data(url.absoluteString.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    /// Где лежат файлы на диске
    private func localFileURL(for key: String, ext: String?) -> URL {
        let base = FileManager.default.urls(
            for: .cachesDirectory,
            in: .userDomainMask
        )[0].appendingPathComponent("MediaCache", isDirectory: true)

        let filename: String
        if let ext, !ext.isEmpty {
            filename = "\(key).\(ext)"
        } else {
            filename = key
        }

        return base.appendingPathComponent(filename)
    }

    private func ensureDirectory(for fileURL: URL) throws {
        let dir = fileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: dir.path) {
            try FileManager.default.createDirectory(
                at: dir,
                withIntermediateDirectories: true
            )
        }
    }
}


