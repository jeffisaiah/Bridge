//
//  QuickReplyViewModel.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

@MainActor
@Observable
class QuickReplyViewModel {
    
    static func save(reply: QuickReply) async -> String? {
        let db = Firestore.firestore()
        do {
            guard !reply.messageId.isEmpty else {
                print("😡 ERROR: QuickReply must have a messageId")
                return nil
            }
            
            let encoder = Firestore.Encoder()
            let data = try encoder.encode(reply)
            
            if let id = reply.id {
                // Update existing
                try await db.collection("messages").document(reply.messageId)
                    .collection("quickReplies").document(id).setData(data, merge: false)
                return id
            } else {
                // Create new
                let docRef = try await db.collection("messages").document(reply.messageId)
                    .collection("quickReplies").addDocument(data: data)
                return docRef.documentID
            }
        } catch {
            print("😡 ERROR: Saving quick reply failed: \(error.localizedDescription)")
            return nil
        }
    }
}

