//
//  TeacherMessageDetailView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseFirestore

struct TeacherMessageDetailView: View {
    let message: Message
    @Environment(\.dismiss) private var dismiss
    @State private var showingDeleteAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var quickReplies: [QuickReply] = []
    @State private var formResponses: [FormResponse] = []
    @State private var quickRepliesListener: ListenerRegistration?
    @State private var formResponsesListener: ListenerRegistration?
    private let db = Firestore.firestore()
    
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
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        return formatter.string(from: message.timestamp)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(message.title)
                        .font(.title2)
                        .bold()
                    
                    HStack {
                        Text(message.category.capitalized)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(categoryColor.opacity(0.2))
                            .foregroundColor(categoryColor)
                            .cornerRadius(8)
                        
                        Text(formattedDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                Text(message.body)
                    .font(.body)
                
                if message.hasForm && !message.formQuestion.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Form Question:")
                            .font(.headline)
                        Text(message.formQuestion)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                if !quickReplies.isEmpty || !formResponses.isEmpty {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Parent Responses")
                            .font(.headline)
                        
                        if !quickReplies.isEmpty {
                            ForEach(quickReplies) { reply in
                                QuickReplySummaryRow(reply: reply)
                            }
                        }
                        
                        if !formResponses.isEmpty {
                            ForEach(formResponses) { response in
                                FormResponseSummaryRow(formResponse: response)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .onAppear {
            loadQuickRepliesForMessage()
            loadFormResponsesForMessage()
        }
        .onDisappear {
            quickRepliesListener?.remove()
            quickRepliesListener = nil
            formResponsesListener?.remove()
            formResponsesListener = nil
        }
        .navigationTitle("Message")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .alert("Delete Message", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                Task {
                    await deleteMessage()
                }
            }
        } message: {
            Text("Are you sure you want to delete this message? This action cannot be undone.")
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func deleteMessage() async {
        MessageViewModel.delete(message: message)
        await MainActor.run {
            dismiss()
        }
    }
    
    private func loadQuickRepliesForMessage() {
        guard let messageId = message.id, !messageId.isEmpty else { return }
        
        quickRepliesListener?.remove()
        
        quickRepliesListener = db.collection("messages").document(messageId)
            .collection("quickReplies")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("😡 ERROR: Loading quick replies for message failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    Task { @MainActor in
                        self.quickReplies = []
                    }
                    return
                }
                
                let replies = documents.compactMap { doc -> QuickReply? in
                    do {
                        var reply = try doc.data(as: QuickReply.self)
                        reply.id = doc.documentID
                        return reply
                    } catch {
                        print("😡 ERROR: Decoding QuickReply failed: \(error.localizedDescription)")
                        return nil
                    }
                }
                
                Task { @MainActor in
                    self.quickReplies = replies
                }
            }
    }
    
    private func loadFormResponsesForMessage() {
        guard let messageId = message.id, !messageId.isEmpty else { return }
        
        // Remove existing listener to avoid duplicates
        formResponsesListener?.remove()
        
        formResponsesListener = db.collection("messages").document(messageId)
            .collection("formResponses")
            .order(by: "timestamp", descending: false) // oldest first
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("😡 ERROR: Loading form responses for message failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    Task { @MainActor in
                        self.formResponses = []
                    }
                    return
                }
                
                let responses = documents.compactMap { doc -> FormResponse? in
                    do {
                        var response = try doc.data(as: FormResponse.self)
                        response.id = doc.documentID
                        return response
                    } catch {
                        print("😡 ERROR: Decoding FormResponse failed: \(error.localizedDescription)")
                        return nil
                    }
                }
                
                Task { @MainActor in
                    self.formResponses = responses
                }
            }
    }
}

struct QuickReplySummaryRow: View {
    let reply: QuickReply
    
    private var typeLabel: String {
        switch reply.type {
        case "got_it":
            return "Got it"
        case "question":
            return "Parent has a question"
        case "call_me":
            return "Please call me"
        default:
            return reply.type
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: reply.timestamp)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(typeLabel)
                .font(.subheadline)
            
            HStack {
                Text(reply.parentEmail ?? reply.parentId)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct FormResponseSummaryRow: View {
    let formResponse: FormResponse
    
    private var responseLabel: String {
        switch formResponse.response.lowercased() {
        case "yes":
            return "YES"
        case "no":
            return "NO"
        default:
            return formResponse.response.uppercased()
        }
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: formResponse.timestamp)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Form response: \(responseLabel)")
                .font(.subheadline)
            
            HStack {
                Text(formResponse.parentEmail ?? formResponse.parentId)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(formattedDate)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        TeacherMessageDetailView(
            message: Message(
                id: "test",
                title: "Sample Message",
                body: "This is a sample message body with some content.",
                category: "urgent",
                timestamp: Date(),
                teacherId: "teacher1",
                hasForm: true,
                formQuestion: "Can your child attend the field trip?"
            )
        )
    }
}

