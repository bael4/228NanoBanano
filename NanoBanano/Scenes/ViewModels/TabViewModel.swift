//
//  TabViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import Combine

class TabViewModel: ObservableObject {
    @Published var selectedTab: TabBar = .aiChat
}


