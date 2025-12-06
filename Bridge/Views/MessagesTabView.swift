//
//  MessagesTabView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseFirestore

struct MessagesTabView: View {
    let bridgeUser: BridgeUser
    
    @State private var messages: [Message] = []
    @State private var showNewMessage = false
    @State private var sheetId = 0
    @State private var listener: ListenerRegistration?
    
    private let db = Firestore.firestore()
    
    var body: some View {
        List {
            if messages.isEmpty {
                VStack(spacing: 16) {
                    Text("No messages yet.")
                        .foregroundColor(.secondary)
                    
                    Button {
                        showNewMessage = true
                    } label: {
                        Label("Create Your First Message", systemImage: "plus.circle.fill")
                            .font(.headline)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .listRowBackground(Color.clear)
            } else {
                Section {
                    ForEach(messages) { message in
                        NavigationLink {
                            TeacherMessageDetailView(message: message)
                        } label: {
                            TeacherMessageRowView(message: message)
                        }
                    }
                } header: {
                    HStack {
                        Text("Your Messages")
                        Spacer()
                        Button {
                            sheetId += 1
                            showNewMessage = true
                        } label: {
                            Label("New Message", systemImage: "plus.circle.fill")
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .navigationTitle("Messages")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    sheetId += 1
                    showNewMessage = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showNewMessage) {
            NewMessageView(bridgeUser: bridgeUser)
                .id(sheetId)
        }
        .onAppear {
            startListening()
        }
        .onDisappear {
            stopListening()
        }
    }
    
    private func startListening() {
        // Avoid multiple listeners
        guard listener == nil else { return }
        guard let teacherId = bridgeUser.id, !teacherId.isEmpty else {
            print("😡 ERROR: Teacher ID is missing")
            return
        }
        
        
        listener = db.collection("messages")
            .whereField("teacherId", isEqualTo: teacherId)
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { querySnapshot, error in
                
                if let error = error {
                    print("😡 ERROR: Loading messages failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else {
                    DispatchQueue.main.async {
                        self.messages = []
                    }
                    return
                }
                
                let newMessages: [Message] = documents.compactMap { document in
                    let data = document.data()
                    
                    var message = Message()
                    message.id = document.documentID
                    message.title = data["title"] as? String ?? ""
                    message.body = data["body"] as? String ?? ""
                    message.category = data["category"] as? String ?? "general"
                    message.teacherId = data["teacherId"] as? String ?? ""
                    message.hasForm = data["hasForm"] as? Bool ?? false
                    message.formQuestion = data["formQuestion"] as? String ?? ""
                    
                    if let ts = data["timestamp"] as? Timestamp {
                        message.timestamp = ts.dateValue()
                    } else {
                        message.timestamp = Date.distantPast
                    }
                    
                    return message
                }
                .sorted { $0.timestamp > $1.timestamp }
                
                DispatchQueue.main.async {
                    self.messages = newMessages
                    print("📱 DEBUG: Listener updated messages: \(newMessages.count) docs")
                }
            }
    }
    
    private func stopListening() {
        if let listener = listener {
            print("🛑 STOP LISTENER")
            listener.remove()
            self.listener = nil
        }
    }
}

struct TeacherMessageRowView: View {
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
            
            Text(message.body)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        MessagesTabView(
            bridgeUser: BridgeUser(
                id: "test",
                email: "teacher@example.com",
                role: "teacher",
                language: "es"
            )
        )
    }
}
