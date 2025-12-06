//
//  ResponsesTabView.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import SwiftUI
import FirebaseFirestore

// Structure to hold a message with its responses
struct MessageWithResponses: Identifiable {
    var id: String { messageId }
    let messageId: String
    var message: Message?
    var quickReplies: [QuickReply] = []
    var formResponses: [FormResponse] = []
}

struct ResponsesTabView: View {
    @State private var groupedResponses: [MessageWithResponses] = []
    @State private var quickRepliesListener: ListenerRegistration?
    @State private var formResponsesListener: ListenerRegistration?
    private let db = Firestore.firestore()
    
    var body: some View {
        List {
                if !groupedResponses.isEmpty {
                    ForEach(groupedResponses) { group in
                        Section {
                            // Quick Replies for this message
                            if !group.quickReplies.isEmpty {
                                ForEach(group.quickReplies) { reply in
                                    QuickReplyRowView(reply: reply)
                                }
                            }
                            
                            // Form Responses for this message
                            if !group.formResponses.isEmpty {
                                ForEach(group.formResponses) { response in
                                    FormResponseRowView(formResponse: response)
                                }
                            }
                        } header: {
                            MessageHeaderView(message: group.message, messageId: group.messageId)
                        }
                    }
                } else {
                    Text("No responses yet.")
                        .foregroundColor(.secondary)
                        .listRowBackground(Color.clear)
                }
            }
            .onAppear {
                loadResponses()
            }
            .onDisappear {
                quickRepliesListener?.remove()
                quickRepliesListener = nil
                formResponsesListener?.remove()
                formResponsesListener = nil
            }
    }
    
    private func loadResponses() {
        // Remove existing listeners to avoid duplicates
        quickRepliesListener?.remove()
        formResponsesListener?.remove()
        
        // Load Quick Replies
        quickRepliesListener = db.collectionGroup("quickReplies")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("😡 ERROR: Loading quick replies failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    Task { @MainActor in
                        self.updateGroupedResponses(quickReplies: [], formResponses: nil)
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
                    self.updateGroupedResponses(quickReplies: replies, formResponses: nil)
                }
            }
        
        // Load Form Responses
        formResponsesListener = db.collectionGroup("formResponses")
            .order(by: "timestamp", descending: true)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("😡 ERROR: Loading form responses failed: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    Task { @MainActor in
                        self.updateGroupedResponses(quickReplies: nil, formResponses: [])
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
                    self.updateGroupedResponses(quickReplies: nil, formResponses: responses)
                }
            }
    }
    
    @MainActor
    private func updateGroupedResponses(quickReplies: [QuickReply]?, formResponses: [FormResponse]?) {
        // Extract existing data from groupedResponses for merging
        var allQuickReplies: [QuickReply] = []
        var allFormResponses: [FormResponse] = []
        
        // Extract current quick replies from existing groups
        for group in groupedResponses {
            allQuickReplies.append(contentsOf: group.quickReplies)
        }
        
        // Extract current form responses from existing groups
        for group in groupedResponses {
            allFormResponses.append(contentsOf: group.formResponses)
        }
        
        // Update with new data if provided
        if let replies = quickReplies {
            allQuickReplies = replies
        }
        if let responses = formResponses {
            allFormResponses = responses
        }
        
        // Group by messageId
        var messageMap: [String: (quickReplies: [QuickReply], formResponses: [FormResponse])] = [:]
        
        // Add quick replies
        for reply in allQuickReplies {
            if messageMap[reply.messageId] == nil {
                messageMap[reply.messageId] = (quickReplies: [], formResponses: [])
            }
            messageMap[reply.messageId]?.quickReplies.append(reply)
        }
        
        // Add form responses
        for response in allFormResponses {
            if messageMap[response.messageId] == nil {
                messageMap[response.messageId] = (quickReplies: [], formResponses: [])
            }
            messageMap[response.messageId]?.formResponses.append(response)
        }
        
        // Create MessageWithResponses array
        var updatedGroups: [MessageWithResponses] = []
        
        for (messageId, responses) in messageMap {
            var quickReplies = responses.quickReplies
            var formResponses = responses.formResponses
            
            // Sort by timestamp (oldest first for conversation order)
            quickReplies.sort { $0.timestamp < $1.timestamp }
            formResponses.sort { $0.timestamp < $1.timestamp }
            
            updatedGroups.append(MessageWithResponses(
                messageId: messageId,
                message: nil,
                quickReplies: quickReplies,
                formResponses: formResponses
            ))
        }
        
        // Fetch message details for each group
        Task {
            for index in updatedGroups.indices {
                if let message = await fetchMessage(messageId: updatedGroups[index].messageId) {
                    await MainActor.run {
                        updatedGroups[index].message = message
                    }
                }
            }
            
            await MainActor.run {
                // Sort groups by most recent response timestamp (newest first)
                updatedGroups.sort { group1, group2 in
                    let group1Latest = max(
                        group1.quickReplies.map { $0.timestamp }.max() ?? Date.distantPast,
                        group1.formResponses.map { $0.timestamp }.max() ?? Date.distantPast
                    )
                    let group2Latest = max(
                        group2.quickReplies.map { $0.timestamp }.max() ?? Date.distantPast,
                        group2.formResponses.map { $0.timestamp }.max() ?? Date.distantPast
                    )
                    return group1Latest > group2Latest
                }
                
                self.groupedResponses = updatedGroups
            }
        }
    }
    
    private func fetchMessage(messageId: String) async -> Message? {
        do {
            let document = try await db.collection("messages").document(messageId).getDocument()
            guard document.exists else {
                return nil
            }
            var message = try document.data(as: Message.self)
            message.id = document.documentID
            return message
        } catch {
            print("😡 ERROR: Fetching message failed: \(error.localizedDescription)")
            return nil
        }
    }
}

struct MessageHeaderView: View {
    let message: Message?
    let messageId: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let message = message {
                Text(message.title)
                    .font(.headline)
                if !message.body.isEmpty {
                    Text(message.body)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            } else {
                Text("Message ID: \(messageId)")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct QuickReplyRowView: View {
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

struct FormResponseRowView: View {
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
        ResponsesTabView()
    }
}

