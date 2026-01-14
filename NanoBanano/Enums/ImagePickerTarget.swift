//
//  ImagePickerTarget.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation

enum ImagePickerTarget: Identifiable {
    
    case general
    case prompt
    
    var id: String {
        switch self {
        case .general: return "general"
        case .prompt: return "prompt"
        }
    }
}

