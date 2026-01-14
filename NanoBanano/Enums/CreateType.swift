//
//  CreateType.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation

enum CreateType: String, Codable, CaseIterable {
    
    case photo = "Photo"
    case video = "Video"

    var title: String {
        switch self {
        case .video:
            return "Video"
        case .photo:
            return "Photo"
        }
    }
   
    var icon: String {
        switch self {
        case .video:
            return "video.circle"
        case .photo:
            return "photo.circle"
        }
    }
}

