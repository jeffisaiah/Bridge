//
//  RootView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI

struct RootView: View {
    let bridgeUser: BridgeUser
    let onLogout: () -> Void
    
    var body: some View {
        NavigationStack {
            if bridgeUser.role == "parent" {
                ParentHomeView(bridgeUser: bridgeUser, onLogout: onLogout)
            } else if bridgeUser.role == "teacher" {
                TeacherHomeView(bridgeUser: bridgeUser, onLogout: onLogout)
                    .navigationTitle("Bridge")
                    .toolbarBackground(.visible, for: .navigationBar)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button {
                                onLogout()
                            } label: {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                            }
                            .accessibilityLabel("Log Out")
                        }
                    }
            } else {
                Text("Unknown role: \(bridgeUser.role)")
            }
        }
    }
}

#Preview {
    RootView(
        bridgeUser: BridgeUser(id: "test", email: "test@example.com", role: "parent", language: "en"),
        onLogout: {}
    )
}

