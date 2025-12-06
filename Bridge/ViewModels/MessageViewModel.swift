//
//  MessageViewModel.swift
//  Bridge
//
//  Created by Jeff Gutierrez on 12/3/25.
//

import Foundation
import FirebaseFirestore

@Observable
class MessageViewModel {
    
    static func save(message: Message) async -> String? {
        let db = Firestore.firestore()
        do {
            print("📝 DEBUG: MessageViewModel.save() called")
            print("📝 DEBUG: Message title: '\(message.title)'")
            print("📝 DEBUG: Message teacherId: '\(message.teacherId)'")
            print("📝 DEBUG: Message id: \(message.id ?? "nil")")
            
            if let id = message.id {
                // Update existing
                print("📝 DEBUG: Updating existing message with id: \(id)")
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(message)
                print("📝 DEBUG: Encoding successful, data size: \(data.count) bytes")
                try await db.collection("messages").document(id).setData(data, merge: false)
                print("📝 DEBUG: Successfully updated message in Firestore")
                return id
            } else {
                // Create new
                print("📝 DEBUG: Creating new message")
                let encoder = Firestore.Encoder()
                let data = try encoder.encode(message)
                print("📝 DEBUG: Encoding successful, data size: \(data.count) bytes")
                let docRef = try await db.collection("messages").addDocument(data: data)
                print("📝 DEBUG: Successfully created message in Firestore with id: \(docRef.documentID)")
                return docRef.documentID
            }
        } catch {
            print("😡 ERROR: Saving message failed: \(error)")
            print("😡 ERROR: Error type: \(type(of: error))")
            print("😡 ERROR: Error localizedDescription: \(error.localizedDescription)")
            if let encodingError = error as? EncodingError {
                print("😡 ERROR: Encoding error details: \(encodingError)")
            }
            return nil
        }
    }
    
    static func delete(message: Message) {
        let db = Firestore.firestore()
        guard let id = message.id else { return }
        Task {
            do {
                try await db.collection("messages").document(id).delete()
            } catch {
                print("😡 ERROR: Deleting message failed: \(error.localizedDescription)")
            }
        }
    }
}

