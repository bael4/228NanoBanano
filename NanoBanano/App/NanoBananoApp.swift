//
//  NanoBananoApp.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 17/12/25.
//

import SwiftUI
import AppTrackingTransparency
import AdSupport
import ApphudSDK

@main
struct NanoBananoApp: App {

    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var onboardViewModel = OnboardViewModel()
    @StateObject private var iapViewModel = IAPViewModel()
    @StateObject private var tokenManager: TokenManager = .shared
    @StateObject private var userManager: UserManager = .shared
    @StateObject private var permissionManager = PermissionManager.shared
    @StateObject private var videoGenerationViewModel = AIVideoGenerationViewModel()
    @StateObject private var photoGenerationViewModel = AIPhotoGenerationViewModel()

    @Environment(\.scenePhase) private var scenePhase
    @State private var isFirstLaunch: Bool = false
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                VStack {
                    switch appViewModel.flow {
                    case .splash:
                        SplashView()
                    case .onboarding:
                        OnboardView()
                    case .tab:
                        MainTabView()
                    }
                }
                .environmentObject(appViewModel)
                .environmentObject(onboardViewModel)
                .environmentObject(iapViewModel)
                .environmentObject(tokenManager)
                .environmentObject(userManager)
                .environmentObject(permissionManager)
                .environmentObject(videoGenerationViewModel)
                .environmentObject(photoGenerationViewModel)
            }
            .task {
                await startApp()
            }

        }
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .active:
                if isFirstLaunch && userManager.isVideoLogIn && userManager.isPhotoLogIn {
                    tokenManager.startPeriodicUpdate()
                }
            case .inactive, .background:
                tokenManager.stopPeriodicUpdate()
            @unknown default:
                break
            }
        }

    }

    @MainActor
    func startApp() async {
        
        print("[App] start pipeline")

        isFirstLaunch = true

        await Apphud.startAsync(apiKey: AppConstants.apphudKey)

        print("апхад готов")

        Apphud.setDeviceIdentifiers(
            idfa: nil,
            idfv: UIDevice.current.identifierForVendor?.uuidString
        )
        
        fetchIDFA()

        print("трекинг готов")

        await login()

        print("logins ready")

        await videoGenerationViewModel.loadVideoTemplates()
        await photoGenerationViewModel.fetchImageTemplates()

        tokenManager.startPeriodicUpdate()

        print("[App] app ready")
    }

    func fetchIDFA() {
        if #available(iOS 14.5, *) {
            DispatchQueue.main.asyncAfter(deadline: .now()+2.0) {
                ATTrackingManager.requestTrackingAuthorization { status in
                    guard status == .authorized else {return}
                    let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                    Apphud.setDeviceIdentifiers(idfa: idfa, idfv: UIDevice.current.identifierForVendor?.uuidString)
                }
            }
        }
    }
    
    func login() async {
        await userManager.videoGenerationLogin()
        print("видео логин готов")
        await userManager.imageGenerationLogin()
        print("фото логин готов")
    }


}

extension Apphud {
    static func startAsync(apiKey: String) async {
        await withCheckedContinuation { continuation in
            Apphud.start(apiKey: apiKey) { _ in
                continuation.resume()
            }
        }
    }
}
