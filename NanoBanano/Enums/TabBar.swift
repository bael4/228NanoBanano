//
//  TabBar.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import Foundation

enum TabBar: CaseIterable {
    
    case aiChat
    case effects
    case history
    case settings
    
    var title: String {
        switch self {
        case .aiChat:
            return "AI Chat"
        case .effects:
            return "Effects"
        case .history:
            return "History"
        case .settings:
            return "Settings"
        }
    }

    var iconName: String {
        switch self {
        case .aiChat:
            return "message.fill"
        case .effects:
            return "photo.tv"
        case .history:
            return "folder.fill"
        case .settings:
            return "gearshape.fill"
        }
    }

}

