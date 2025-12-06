//
//  NewMessageView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI

struct NewMessageView: View {
    let bridgeUser: BridgeUser
    
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var bodyText = ""
    @State private var category = "general"
    @State private var hasForm = false
    @State private var formQuestion = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $title)
                } header: {
                    Text("Title")
                }
                
                Section {
                    TextEditor(text: $bodyText)
                        .frame(height: 150)
                } header: {
                    Text("Message Body")
                }
                
                Section {
                    Picker("Category", selection: $category) {
                        Text("General").tag("general")
                        Text("Homework").tag("homework")
                        Text("Event").tag("event")
                        Text("Urgent").tag("urgent")
                    }
                } header: {
                    Text("Category")
                }
                
                Section {
                    Toggle("Include quick response question?", isOn: $hasForm)
                    
                    if hasForm {
                        TextField("Question", text: $formQuestion)
                    }
                } header: {
                    Text("Optional Form")
                }
            }
            .navigationTitle("New Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Send") {
                        Task {
                            await sendMessage()
                        }
                    }
                    .disabled(title.isEmpty || bodyText.isEmpty)
                }
            }
            .alert("Error", isPresented: $showingAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func sendMessage() async {
        guard let teacherId = bridgeUser.id, !teacherId.isEmpty else {
            alertMessage = "Teacher ID is missing"
            showingAlert = true
            return
        }
        
        var message = Message()
        message.title = title
        message.body = bodyText
        message.category = category
        message.hasForm = hasForm
        message.formQuestion = hasForm ? formQuestion : ""
        message.teacherId = teacherId
        message.timestamp = Date()
        
        if await MessageViewModel.save(message: message) != nil {
            print("✅ MESSAGE SAVED TO FIRESTORE: \(title)")
            await MainActor.run {
                dismiss()
            }
        } else {
            alertMessage = "Failed to send message. Please try again."
            showingAlert = true
        }
    }
}

#Preview {
    NewMessageView(
        bridgeUser: BridgeUser(
            id: "test",
            email: "teacher@example.com",
            role: "teacher",
            language: "es"
        )
    )
}
