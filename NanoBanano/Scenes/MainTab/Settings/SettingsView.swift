//
//  SettingsView.swift
//  NanoBanano
//
//  Created by Баэль Рыспеков on 18/12/25.
//


import SwiftUI

struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss
    
    // MARK: - View Models & Environment
    @EnvironmentObject private var settingsViewModel: SettingsViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var permissionManager: PermissionManager
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var appRateViewModel: AppRateViewModel

    // MARK: - Body
    var body: some View {
        
        VStack(alignment: .leading,spacing: 20) {

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    if iapViewModel.isSubscribed {
                        subDataView
                    }
                    supportSection
                    purchasesSection
                    contactSection
                    versionInfo
                }
            }
            .contentMargins(.bottom, 100, for: .scrollContent)
        }
        .padding(.horizontal, 16)
        
        .background(Colors.background_primary)
        .onChange(of: permissionManager.notificationPermissionStatus) { _, newValue in
            settingsViewModel.notificationsEnabled = newValue == .authorized
        }
        .onAppear {
            permissionManager.updateNotificationPermissionStatus()
            settingsViewModel.notificationsEnabled = permissionManager.notificationPermissionStatus == .authorized
        }
        .alert("Clear cache?", isPresented: $settingsViewModel.showDeletion) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                clearCache()
            }
        } message: {
            Text("This will permanently remove all saved videos, images, and previews from your device.")
        }
        
    }

}

// MARK: - View Components
private extension SettingsView {


    private var supportSection: some View {
        SettingsSection(title: "Support us", items: [
            .button(
                icon: "star",
                text: "Rate app",
                action: {
                    appRateViewModel.openAppStore()
                }
            ),
            .button(
                icon: "square.and.arrow.up",
                text: "Share with friends",
                action: {
                    shareApp()
                }
            ),
        ])
    }
    
   private var purchasesSection: some View {
        SettingsSection(title: "Purchases & Actions", items: [
            .button(
                icon: "sparkles",
                text: "Upgrade plan",
                action: {
                    navigationManager.showSubView = true
                }
            ),
            .toggle(
                icon: "bell",
                text: "Notification",
                isOn: notificationBinding
            ),
            .withText(icon: "trash", text: "Clear cache", detailText: "\(settingsViewModel.cashMB) MB", action: {
                settingsViewModel.showDeletion = true
            }),
            .button(
                icon: "arrow.clockwise.icloud",
                text: "Restore Purchases",
                action: {
                    restorePurchases()
                }
            )
        ])
    }

   private var contactSection: some View {
        SettingsSection(title: "Info & legal", items: [
            .button(
                icon: "text.bubble.rtl",
                text: "Contact us",
                action: {
                    settingsViewModel.contactUs()
                }
            ),
            .button(
                icon: "folder.badge.person.crop",
                text: "Privacy Policy",
                action: {
                    openURL(AppConstants.privacyPolicyLink)
                }
            ),
            .button(
                icon: "text.document",
                text: "Usage Policy",
                action: {
                    openURL(AppConstants.termsOfUseLink)
                }
            )
        ])
    }
    
   private var versionInfo: some View {
        Text("Version: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")")
            .font(.system(size: 12, weight: .regular))
            .foregroundColor(Colors.white.opacity(0.6))
            .padding()
    }
    
    private var subDataView: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Subscription details")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(Colors.white)
                    Text("Information on subscription\nbenefits and prices")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Colors.white.opacity(0.4))
                }
                Spacer()
                Image(systemName: "sparkles")
                    .frame(width: 32, height: 32)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(Colors.label_primaryInverted)
                    .background(Colors.accent_primary)
                    .clipShape(.circle)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack() {
                    Text("Tokens to generate:")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Colors.white)
                    Spacer()
                    HStack(spacing: 8) {
                        HStack(spacing: .zero) {
                            Text("\(tokenManager.videoAvailableGenerations)")
                                .foregroundColor(Colors.white.opacity(0.6))
                                .font(.system(size: 16, weight: .regular))
                            Text(" / ")
                                .foregroundColor(Colors.white)
                                .font(.system(size: 17, weight: .semibold))
                            Text("4000")
                                .foregroundColor(Colors.white)
                                .font(.system(size: 17, weight: .semibold))
                        }
                    }
                }
                HStack(spacing: .zero) {
                    Text("Cost of generation: ")
                        .foregroundColor(Colors.white.opacity(0.4))
                    Text("30 tokens")
                        .foregroundColor(Colors.accent_primary)
                    Spacer()
                }
                .font(.system(size: 13, weight: .regular))
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.init(hex: "#B4B2B0"), lineWidth: 0.5)
            )

            Button(action: {
                navigationManager.showTokenView = true
            }) {
                HStack(spacing: .zero) {
                    Image(systemName: "sparkles")
                        .frame(width: 32, height: 32)
                    Text("Buy")
                }
                .font(.system(size: 17, weight: .regular))
                .foregroundColor(Colors.label_primaryInverted)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(Colors.accent_primary)
                .cornerRadius(40)
            }

        }
        .padding(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Colors.accent_primary, lineWidth: 2)
        )
        .cornerRadius(16)
    }

}

// MARK: - Computed Properties
private extension SettingsView {
    
  private  var notificationBinding: Binding<Bool> {
        Binding(
            get: { settingsViewModel.notificationsEnabled },
            set: { newValue in
                handleNotificationToggle(newValue)
            }
        )
    }
}

// MARK: - Actions
private extension SettingsView {
    
  private  func shareApp() {
        if let url = URL(string: AppConstants.appStoreLink) {
            DispatchQueue.main.async {
                CommonManager.shared.shareApp(url: url)
            }
        }
    }
    
   private func handleNotificationToggle(_ newValue: Bool) {
        if permissionManager.notificationPermissionStatus == .notDetermined {
            permissionManager.requestLocalNotificationPermission {}
        } else if permissionManager.notificationPermissionStatus == .denied {
            permissionManager.openSettings()
        }
        
        if newValue {
            settingsViewModel.notificationsEnabled = newValue
        } else {
            permissionManager.openSettings()
        }
    }
    
   private func restorePurchases() {
        Task {
            await iapViewModel.restore()
        }
    }
    
   private func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }
    
    func clearCache() {
        CacheManager.shared.clearCache(coreDataManager: coreDataManager)
        settingsViewModel.cashMB = CacheManager.shared.calculateCacheSize()
    }
}
