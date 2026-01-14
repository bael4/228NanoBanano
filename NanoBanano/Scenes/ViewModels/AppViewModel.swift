//
//  AppViewModel.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import Combine

@MainActor
class AppViewModel: ObservableObject {
    
    @Published var flow: AppFlow = .splash
}

