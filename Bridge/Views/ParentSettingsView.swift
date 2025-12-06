//
//  ParentSettingsView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/5/25.
//

import SwiftUI

struct ParentSettingsView: View {
    let bridgeUser: BridgeUser
    @State private var editedBridgeUser: BridgeUser
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    @Environment(\.dismiss) private var dismiss
    
    init(bridgeUser: BridgeUser) {
        self.bridgeUser = bridgeUser
        self._editedBridgeUser = State(initialValue: bridgeUser)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(UILocalizationService.localizedString("account", language: bridgeUser.language)) {
                    Text(editedBridgeUser.email)
                        .foregroundColor(.secondary)
                }
                
                Section(UILocalizationService.localizedString("preferred_language", language: bridgeUser.language)) {
                    Picker(UILocalizationService.localizedString("language", language: bridgeUser.language), selection: $editedBridgeUser.language) {
                        Text(UILocalizationService.localizedString("english", language: bridgeUser.language)).tag("en")
                        Text(UILocalizationService.localizedString("spanish", language: bridgeUser.language)).tag("es")
                        Text(UILocalizationService.localizedString("vietnamese", language: bridgeUser.language)).tag("vi")
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle(UILocalizationService.localizedString("settings", language: bridgeUser.language))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(UILocalizationService.localizedString("close", language: bridgeUser.language)) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(UILocalizationService.localizedString("save", language: bridgeUser.language)) {
                        Task {
                            await saveSettings()
                        }
                    }
                }
            }
            .alert(alertTitle, isPresented: $showingAlert) {
                Button(UILocalizationService.localizedString("ok", language: bridgeUser.language), role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func saveSettings() async {
        guard editedBridgeUser.id != nil else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("unable_to_save", language: bridgeUser.language)
                showingAlert = true
            }
            return
        }
        
        if await BridgeUserViewModel.save(user: editedBridgeUser) != nil {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("success", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("settings_saved", language: bridgeUser.language)
                showingAlert = true
            }
            // Dismiss after a short delay to show success message
            try? await Task.sleep(for: .milliseconds(500))
            await MainActor.run {
                dismiss()
            }
        } else {
            await MainActor.run {
                alertTitle = UILocalizationService.localizedString("error", language: bridgeUser.language)
                alertMessage = UILocalizationService.localizedString("save_failed", language: bridgeUser.language)
                showingAlert = true
            }
        }
    }
}

#Preview {
    ParentSettingsView(
        bridgeUser: BridgeUser(
            id: "test",
            email: "parent@example.com",
            role: "parent",
            language: "en"
        )
    )
}

