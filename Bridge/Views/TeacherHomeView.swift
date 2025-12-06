//
//  TeacherHomeView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI

struct TeacherHomeView: View {
    let bridgeUser: BridgeUser
    let onLogout: () -> Void
    
    var body: some View {
        TabView {
            MessagesTabView(bridgeUser: bridgeUser)
                .tabItem {
                    Label("Messages", systemImage: "text.bubble")
                }
            
            LogisticsTabView()
                .tabItem {
                    Label("Logistics", systemImage: "car.fill")
                }
            
            ResponsesTabView()
                .tabItem {
                    Label("Responses", systemImage: "bubble.left.and.text.bubble.right")
                }
        }
    }
}

#Preview {
    TeacherHomeView(
        bridgeUser: BridgeUser(id: "test", email: "teacher@example.com", role: "teacher", language: "es"),
        onLogout: {}
    )
}
