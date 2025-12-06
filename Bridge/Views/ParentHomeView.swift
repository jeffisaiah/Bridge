//
//  ParentHomeView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseFirestore

struct ParentHomeView: View {
    let bridgeUser: BridgeUser
    let onLogout: () -> Void
    @FirestoreQuery(collectionPath: "messages") var messages: [Message]
    @State private var showEarlyPickup = false
    @State private var showAbsence = false
    @State private var showSettings = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(UILocalizationService.localizedString("hi_greeting", language: bridgeUser.language).replacingOccurrences(of: "%@", with: bridgeUser.email))
                        .font(.title2)
                        .bold()
                    
                    Text(UILocalizationService.localizedString("school_updates", language: bridgeUser.language))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top)
                
                // Notify the School Section
                VStack(alignment: .leading, spacing: 12) {
                    Text(UILocalizationService.localizedString("notify_school", language: bridgeUser.language))
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack(spacing: 12) {
                        Button {
                            showEarlyPickup = true
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "clock.fill")
                                    .font(.title2)
                                Text(UILocalizationService.localizedString("early_pickup_button", language: bridgeUser.language))
                                    .font(.caption)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(12)
                        }
                        
                        Button {
                            showAbsence = true
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "calendar.badge.minus")
                                    .font(.title2)
                                Text(UILocalizationService.localizedString("absence_button", language: bridgeUser.language))
                                    .font(.caption)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange.opacity(0.1))
                            .foregroundColor(.orange)
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Messages Section
                VStack(alignment: .leading, spacing: 12) {
                    Text(UILocalizationService.localizedString("messages", language: bridgeUser.language))
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if messages.isEmpty {
                        Text(UILocalizationService.localizedString("no_messages", language: bridgeUser.language))
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(messages.sorted(by: { $0.timestamp > $1.timestamp })) { message in
                            NavigationLink {
                                ParentMessageDetailView(message: message, bridgeUser: bridgeUser)
                            } label: {
                                MessageRowView(message: message)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.bottom)
        }
        .navigationTitle(UILocalizationService.localizedString("app_name", language: bridgeUser.language))
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gear")
                }
                .accessibilityLabel(UILocalizationService.localizedString("settings", language: bridgeUser.language))
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    onLogout()
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                }
                .accessibilityLabel(UILocalizationService.localizedString("log_out", language: bridgeUser.language))
            }
        }
        .sheet(isPresented: $showEarlyPickup) {
            EarlyPickupView(bridgeUser: bridgeUser)
        }
        .sheet(isPresented: $showAbsence) {
            AbsenceView(bridgeUser: bridgeUser)
        }
        .sheet(isPresented: $showSettings) {
            ParentSettingsView(bridgeUser: bridgeUser)
        }
    }
}

struct MessageRowView: View {
    let message: Message
    
    var categoryColor: Color {
        switch message.category {
        case "urgent":
            return .red
        case "event":
            return .blue
        case "homework":
            return .purple
        default:
            return .gray
        }
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: message.timestamp)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(message.title)
                .font(.headline)
            
            HStack {
                Text(message.category.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(categoryColor.opacity(0.2))
                    .foregroundColor(categoryColor)
                    .cornerRadius(8)
                
                Spacer()
                
                Text(formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        ParentHomeView(
            bridgeUser: BridgeUser(id: "test", email: "parent@example.com", role: "parent", language: "en"),
            onLogout: {}
        )
    }
}
